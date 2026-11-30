#!/usr/bin/env bash
# =====================================================================
#  Classroom RStudio -- everyday administration
#  Packaged by Robert Bakyayita · MIT License
#  Run from the install folder (default /opt/classroom-rstudio):  sudo ./manage.sh <command>
# =====================================================================
set -euo pipefail
cd "$(dirname "$0")"
DC="docker compose"
KEEP_BACKUPS=${KEEP_BACKUPS:-7}
IMAGE=$(grep -m1 -oE 'wamarobert/classroom-rstudio:[^ ]+' docker-compose.yml || echo wamarobert/classroom-rstudio:1.0.0)

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✔\033[0m %s\n' "$*"; }
bad()  { printf '  \033[31m✘\033[0m %s\n' "$*"; }
envval() { grep "^$1=" .env 2>/dev/null | cut -d= -f2- || true; }

usage() {
  cat <<EOF
Classroom RStudio -- manage.sh

  status                            Is everything running and healthy?
  add-users <file> [--lecturer]     Create accounts from a file: one "studentID" or "studentID, Full Name"
                                    per line. Saves passwords to logins/<date>.csv and printable slips
                                    to logins/<date>.html. Lecturers can edit course materials.
  reset-password <username>         Give a user a new random password
  remove-user <username> [--delete-files]
  list-users                        Show all accounts
  copy-examples <username|--all>    Give the example files and guides to existing accounts (never overwrites)
  logs [all]                        Show setup messages (or "all" logs, live)
  backup                            Back up accounts, everyone's files and course materials (keeps last $KEEP_BACKUPS)
  restore <folder>                  Restore a backup folder made by "backup"
  update                            Download the images named in docker-compose.yml and restart
  stop | start | restart            Stop or start all services (data is kept)
  uninstall [--purge]               Remove the containers (--purge also DELETES all data)

For scripts, confirm without typing:  CONFIRM=RESTORE ./manage.sh restore <folder>

Nightly backup at 02:00 -- add to root's crontab (sudo crontab -e):
  0 2 * * * cd $(pwd) && ./manage.sh backup >> backups/backup.log 2>&1
EOF
}

make_slips() {  # csv -> html
  local csvf=$1 html=$2 url="https://$(envval RSTUDIO_HOST)"
  {
    cat <<EOF
<!doctype html><html><head><meta charset="utf-8"><title>RStudio logins</title><style>
body{font-family:-apple-system,"Segoe UI",Roboto,sans-serif;margin:1cm}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:.6cm}
.slip{border:1px dashed #888;padding:.5cm;break-inside:avoid}
.inst{font-size:10pt;color:#666}.name{font-size:14pt;font-weight:600;margin:2px 0 8px}
th{text-align:left;padding-right:10px;font-weight:500;color:#444}td,th{font-size:11pt;padding:2px 0}
.mono{font-family:Menlo,Consolas,monospace;font-size:13pt}.note{font-size:8.5pt;color:#555;margin-top:8px}
h1{font-size:13pt}@media print{h1{display:none}}</style></head><body>
<h1>RStudio logins -- print and cut along the dashed lines. Keep this file private.</h1><div class="grid">
EOF
    tail -n +2 "$csvf" | while IFS= read -r line; do
      user=$(echo "$line" | awk -F'","' '{print $3}'); pw=$(echo "$line" | awk -F'","' '{print $4}')
      name=$(echo "$line" | awk -F'","' '{print $2}'); [ -n "$pw" ] || continue
      name=${name:-$user}; name=${name//&/&amp;}; name=${name//</&lt;}
      printf '<div class="slip"><div class="inst">%s &middot; RStudio</div><div class="name">%s</div><table><tr><th>Website</th><td>%s</td></tr><tr><th>Username</th><td class="mono">%s</td></tr><tr><th>Password</th><td class="mono">%s</td></tr></table><div class="note">Type the username exactly as shown (lowercase). To change your password: in RStudio open <b>Tools &rarr; Terminal &rarr; New Terminal</b> and type <b>passwd</b>.</div></div>\n' \
        "$(envval INSTITUTION_NAME)" "$name" "$url" "$user" "$pw"
    done
    echo '</div></body></html>'
  } > "$html"
}

cmd_status() {
  bold "Classroom RStudio status  ($(envval INSTITUTION_NAME))"
  for c in rstudio rstudio-caddy; do
    st=$(docker inspect -f '{{.State.Status}}' "$c" 2>/dev/null || echo "missing")
    [ "$st" = running ] && ok "$c: $st" || bad "$c: $st"
  done
  if docker exec rstudio curl -sf -o /dev/null http://localhost:8787/auth-sign-in 2>/dev/null; then ok "RStudio is ready"; else bad "RStudio is not ready yet"; fi
  code=$(curl -sk -o /dev/null -w '%{http_code}' --max-time 10 "https://$(envval RSTUDIO_HOST)/auth-sign-in" || true)
  [ "$code" = 200 ] && ok "Website https://$(envval RSTUDIO_HOST) answers" || bad "Website https://$(envval RSTUDIO_HOST) returned: ${code:-no answer}"
  n=$(docker exec rstudio sh -c 'wc -l < /var/lib/classroom/users.tsv' 2>/dev/null || echo "?")
  s=$(docker exec rstudio sh -c 'pgrep -c rsession || true' 2>/dev/null || echo "?")
  echo "  Accounts: $n   Active R sessions: $s"
  docker stats --no-stream --format '  Memory in use: {{.MemUsage}}' rstudio 2>/dev/null || true
  last=$(ls -1d backups/20* 2>/dev/null | tail -1 || true); echo "  Last backup: ${last:-none yet -- run ./manage.sh backup}"
}

cmd_add_users() {
  local file=${1:-} flag=${2:-}
  [ -f "$file" ] || { echo "Usage: ./manage.sh add-users <file> [--lecturer]   (one \"studentID\" or \"studentID, Full Name\" per line)"; exit 1; }
  mkdir -p logins; chmod 700 logins
  local suffix=""; [ "$flag" = --lecturer ] && suffix="-lecturers"
  local base; base="logins/$(date +%Y-%m-%d_%H%M%S)${suffix}"
  docker exec -i rstudio classroom-users add $flag < "$file" > "$base.csv"
  make_slips "$base.csv" "$base.html"
  chmod 600 "$base.csv" "$base.html"
  ok "$(grep -cE '"(student|lecturer)"$' "$base.csv" || true) account(s) created"
  echo "  Passwords:       $base.csv"
  echo "  Printable slips: $base.html  (open in a browser and print)"
  grep -vE '"(student|lecturer)"$' "$base.csv" | tail -n +2 | awk -F'","' '{gsub(/"/,"",$1); gsub(/"/,"",$5); print "  skipped: " $1 " (" $5 ")"}' || true
}

cmd_backup() {
  local stamp dest
  stamp=$(date +%Y-%m-%d_%H%M); dest="backups/$stamp"
  mkdir -p "$dest"
  bold "Backing up to $dest"
  docker exec rstudio classroom-users sync >/dev/null 2>&1 || true
  docker run --rm --volumes-from rstudio -v "$(pwd)/$dest:/backup" --entrypoint tar "$IMAGE" \
    czf /backup/rstudio-data.tar.gz -C / var/lib/classroom srv/course-materials home
  cp .env "$dest/env.backup"
  chmod -R go-rwx "$dest"
  ok "Saved: $(du -sh "$dest" | cut -f1)"
  ls -1d backups/20* 2>/dev/null | sort | awk -v k="$KEEP_BACKUPS" '{a[NR]=$0} END {for (i=1; i<=NR-k; i++) print a[i]}' |
    while read -r old; do rm -rf "$old"; done || true
  echo "  Copy the backups/ folder to another machine regularly."
}

cmd_restore() {
  local src=${1:-}
  [ -f "$src/rstudio-data.tar.gz" ] || { echo "Usage: ./manage.sh restore backups/<date>"; exit 1; }
  bold "Restore $src -- this REPLACES all current accounts and files."
  local a=${CONFIRM:-}; [ -n "$a" ] || read -r -p "Type RESTORE to continue: " a < /dev/tty
  [ "$a" = RESTORE ] || { echo "Cancelled."; exit 1; }
  $DC stop rstudio >/dev/null
  docker run --rm --volumes-from rstudio -v "$(cd "$src" && pwd):/backup:ro" --entrypoint sh "$IMAGE" -c \
    'find /var/lib/classroom /srv/course-materials /home -mindepth 1 -delete && tar xzf /backup/rstudio-data.tar.gz -C /'
  $DC start rstudio >/dev/null
  ok "Restored. RStudio is starting. Check with: ./manage.sh status"
}

case "${1:-help}" in
  status)          cmd_status ;;
  add-users)       cmd_add_users "${2:-}" "${3:-}" ;;
  reset-password)  [ -n "${2:-}" ] || { echo "Usage: ./manage.sh reset-password <username>"; exit 1; }
                   r=$(docker exec rstudio classroom-users reset-password "$2") && ok "New password for ${r%%,*}:  ${r#*,}" ;;
  remove-user)     [ -n "${2:-}" ] || { echo "Usage: ./manage.sh remove-user <username> [--delete-files]"; exit 1; }
                   docker exec rstudio classroom-users remove "$2" "${3:-}" ;;
  list-users)      docker exec rstudio classroom-users list | column -t -s, ;;
  copy-examples)   docker exec rstudio classroom-users copy-examples "${2:-}" ;;
  logs)            if [ "${2:-}" = all ]; then $DC logs -f --tail 100; else docker logs rstudio 2>&1 | grep -E 'classroom-(setup|users)' || true; fi ;;
  backup)          cmd_backup ;;
  restore)         cmd_restore "${2:-}" ;;
  update)          $DC pull && $DC up -d && ok "Updated. Check with: ./manage.sh status" ;;
  stop)            $DC stop ;;
  start)           $DC up -d ;;
  restart)         $DC restart ;;
  uninstall)
    if [ "${2:-}" = --purge ]; then
      a=${CONFIRM:-}; [ -n "$a" ] || read -r -p "This DELETES all accounts and files. Type DELETE to continue: " a < /dev/tty
      [ "$a" = DELETE ] && $DC down -v || echo "Cancelled."
    else $DC down && ok "Containers removed. Data is kept (start again with: ./manage.sh start)"; fi ;;
  help|-h|--help|*) usage ;;
esac
