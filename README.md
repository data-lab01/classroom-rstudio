# Classroom RStudio

*Packaged by **Robert Bakyayita** · MIT License*

A ready-to-run, multi-user **RStudio Server** for universities. Students and researchers use R
in the browser for statistics, health research, GIS, machine learning and reproducible reports,
on your own server, with nothing to install on their computers.

**Features**
- **R 4.6 with RStudio Server**, based on the Rocker project's `rocker/geospatial`
- **Research packages, pre-installed:**
  - *Data and reports:* tidyverse, R Markdown, Quarto, with PDF output (TeX included), Word and HTML; import from Excel, SPSS, Stata and CSV
  - *Statistics and health research:* lme4, lmerTest, emmeans, survival, survey and srvyr, epiR, epitools, lavaan, psych, metafor and meta, gtsummary, flextable, kableExtra
  - *GIS:* sf, terra, tmap, leaflet
  - *Machine learning:* tidymodels, randomForest, ranger, xgboost, glmnet, caret
  - *Interactive:* shiny, plotly, DT
- **Bulk accounts from a student-ID list**, with random passwords and **printable login slips**
- Every user's files are **private**, with a shared **course-materials** folder that lecturers can edit
- **HTTPS** through Caddy, using a free Let's Encrypt certificate
- Your institution's name on the sign-in page

The example settings are for **Uganda Martyrs University, Nkozi**.

Docker image: [`wamarobert/classroom-rstudio`](https://hub.docker.com/r/wamarobert/classroom-rstudio) (linux/amd64 and linux/arm64)

---

## What you need
- A Linux server (Ubuntu 22.04 or 24.04 recommended) with Docker. The installer can install Docker for you.
- **Memory:** about 1–2 GB per active R user. For example, 16 GB for a class of 10–15 working at once.
- 4 or more CPU cores, and 30 GB or more of disk
- Ports **80** and **443** open
- *(Recommended)* a domain name pointing at the server, such as `rstudio.umu.ac.ug`

## Install (for system administrators)

Everything comes from Docker Hub. Two commands:

```bash
# 1. Get the deployment kit out of the image
sudo docker run --rm -v /opt/classroom-rstudio:/kit wamarobert/classroom-rstudio:1.0.0 get-kit

# 2. Run the installer (it asks for the institution name, web address and first lecturer's ID)
sudo bash /opt/classroom-rstudio/install.sh
```

The installer checks the server, writes the settings, starts RStudio and HTTPS, and creates the
**first lecturer account**. It prints that account's username and password at the end.

**Unattended install:**
```bash
sudo bash /opt/classroom-rstudio/install.sh --yes \
  --name "Uganda Martyrs University, Nkozi" --host rstudio.umu.ac.ug --lecturer staff001
```

<details>
<summary>Alternative: install from GitHub, or configure by hand</summary>

```bash
sudo git clone https://github.com/data-lab01/classroom-rstudio.git /opt/classroom-rstudio
sudo bash /opt/classroom-rstudio/install.sh
```
Or, without the installer: `cp .env.example .env`, edit the 2 lines marked `<-- EDIT`, and run
`sudo docker compose up -d`.
</details>

## Adding students and lecturers
Make a text file with one person per line. The name is optional:
```
2024-B021-10123, Sarah Nakato
2024-B021-10124, Brian Ssempala
```
```bash
sudo ./manage.sh add-users students.txt               # students
sudo ./manage.sh add-users staff.txt --lecturer       # lecturers (can edit course materials)
```
This creates accounts with random passwords and saves:
- `logins/<date>.csv`, the list of usernames and passwords
- `logins/<date>.html`, **printable login slips** (open it in a browser and print)

Usernames are the IDs in lowercase. Users can change their password in RStudio: **Tools → Terminal →
New Terminal**, then type `passwd`.

## Administration: `manage.sh`
Run these from `/opt/classroom-rstudio`:

| Command | What it does |
|---|---|
| `sudo ./manage.sh status` | Health check: services, website, accounts, active R sessions, memory, last backup |
| `sudo ./manage.sh add-users <file> [--lecturer]` | Create accounts, and save the passwords and printable slips |
| `sudo ./manage.sh reset-password <username>` | Give a user a new random password |
| `sudo ./manage.sh remove-user <username> [--delete-files]` | Remove an account (files are kept unless you add `--delete-files`) |
| `sudo ./manage.sh list-users` | Show all accounts |
| `sudo ./manage.sh backup` | Back up accounts, everyone's files and course materials, keeping the last 7 |
| `sudo ./manage.sh restore backups/<date>` | Restore a backup |
| `sudo ./manage.sh update` | Download newer images and restart |
| `sudo ./manage.sh stop` / `start` / `restart` | Stop or start everything (data is kept) |
| `sudo ./manage.sh uninstall [--purge]` | Remove the containers. `--purge` also deletes all data |

**Nightly backups:** run `sudo crontab -e` and add this line:
```
0 2 * * * cd /opt/classroom-rstudio && ./manage.sh backup >> backups/backup.log 2>&1
```

## Course materials
Every user has a `course-materials` folder in their home directory. **Lecturers** can add and edit
files there, and **students** can read and copy them, but can't change them.

## Security
| | |
|---|---|
| Who can sign in | Only accounts created with `manage.sh`. The built-in `rstudio` account and `root` are blocked, and password-less mode can't be turned on. |
| Privacy between users | Each user is a separate Linux account with a private home folder (`chmod 700`) |
| Idle sessions | R sessions are suspended after 2 hours idle, and browsers are signed out after 8 hours |
| Network | Only HTTPS (443) and HTTP (80) are published. RStudio itself isn't exposed. |
| Passwords | Generated randomly (10 characters) and stored as SHA-512 hashes. `logins/` and `backups/` are readable by root only. |

R and the RStudio Terminal let users run programs as **their own account**. That's normal for R, and
it's what makes it useful for research. Users can't read each other's files, but they share the server's
CPU and memory (`RSTUDIO_MEMORY_LIMIT` caps the total). Invite only your students and staff.

## Updating
Make a backup first (`./manage.sh backup`). Then change the version in the `image: wamarobert/classroom-rstudio:...`
line of `docker-compose.yml`, and run `./manage.sh update`. Accounts and files are kept.

## Troubleshooting
- **Something isn't working:** start with `sudo ./manage.sh status`.
- **"Package not found":** users can install extra packages into their own library with `install.packages()`.
  For everyone, add them to `rstudio/r-packages.txt` and rebuild (see below).
- **The server is slow or runs out of memory:** check `./manage.sh status`. Raise `RSTUDIO_MEMORY_LIMIT` in `.env` or add RAM.
- **Certificate errors:** check that the DNS for `RSTUDIO_HOST` points at this server and that ports 80 and 443 are open.

## Building the image yourself
```bash
./sync-kit.sh        # copies the kit into rstudio/kit/ so that get-kit works
docker buildx build --platform linux/amd64,linux/arm64 -t <you>/classroom-rstudio:1.0.0 --push rstudio
```
To customise the packages, edit `rstudio/r-packages.txt` (R) and `rstudio/tex-packages.txt` (TeX, Ubuntu package names).

---

## License
The deployment kit and scripts are released under the [MIT License](LICENSE).
Copyright (c) 2026 Robert Bakyayita. You are free to use, copy, modify and share them, including at public
and private institutions. Please keep the copyright and license notice.

The image contains R (GPL-2 | GPL-3), RStudio Server open source edition (AGPL-3.0, © Posit),
the Rocker project images (GPL-2), CRAN packages and TeX Live under their own free licenses. This project
isn't affiliated with or endorsed by Posit or the R Foundation.

Packaged by **Robert Bakyayita**. Companion projects:
[Classroom Overleaf](https://github.com/data-lab01/classroom-overleaf) ·
[Classroom GitLab](https://github.com/data-lab01/classroom-gitlab) ·
[Classroom JupyterHub](https://github.com/data-lab01/classroom-jupyterhub)
