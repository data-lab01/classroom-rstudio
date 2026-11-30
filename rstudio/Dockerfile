FROM rocker/geospatial:4.6.2

LABEL org.opencontainers.image.title="Classroom RStudio" \
      org.opencontainers.image.description="RStudio Server for universities: R 4.6 with statistics, health research, GIS, machine learning and reporting packages; bulk student accounts." \
      org.opencontainers.image.authors="Robert Bakyayita" \
      org.opencontainers.image.vendor="Robert Bakyayita" \
      org.opencontainers.image.version="1.0.0" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.source="https://github.com/data-lab01/classroom-rstudio"

# ---- TeX for PDF reports (R Markdown / Quarto), from Ubuntu's packages ----
COPY tex-packages.txt /opt/classroom/tex-packages.txt
RUN set -e; apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      $(grep -vE '^\s*(#|$)' /opt/classroom/tex-packages.txt); \
    for f in booktabs.sty longtable.sty multirow.sty threeparttable.sty threeparttablex.sty makecell.sty \
             colortbl.sty pdflscape.sty wrapfig.sty float.sty ulem.sty xltabular.sty xcolor.sty \
             fontspec.sty unicode-math.sty siunitx.sty biblatex.sty pgfplots.sty; do \
      kpsewhich $f >/dev/null || { echo "ERROR: $f missing"; exit 1; }; done; \
    rm -rf /var/lib/apt/lists/* /tmp/*

# ---- Research R packages (binary packages from Posit Package Manager where available) ----
COPY r-packages.txt /opt/classroom/r-packages.txt
RUN set -e; PKGS=$(grep -vE '^\s*(#|$)' /opt/classroom/r-packages.txt | tr '\n' ' '); \
    install2.r --error --skipinstalled -n "$(nproc)" $PKGS; \
    Rscript -e "pk <- strsplit('$PKGS', ' ')[[1]]; miss <- setdiff(pk, rownames(installed.packages())); if (length(miss)) { message('MISSING: ', paste(miss, collapse=', ')); quit(status=1) }"; \
    rm -rf /tmp/downloaded_packages /tmp/*.rds

# ---- Tools used by the health checks; knitr default so kable() tables work in PDF, HTML and Word ----
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/* \
    && printf '%s\n' '# Classroom RStudio: pick the right kable() table format for PDF / HTML / Word output' \
       'options(knitr.table.format = function() if (knitr::is_latex_output()) "latex" else if (knitr::is_html_output()) "html" else "pipe")' \
       >> /usr/local/lib/R/etc/Rprofile.site

# ---- Classroom additions ----
COPY LICENSE /opt/classroom/LICENSE
COPY rserver.conf rsession.conf /etc/rstudio/
COPY login.html.template GUIDE-LECTURERS.md course-welcome.md /opt/classroom/
# Example files and the student guide: every new account starts with ~/examples
COPY examples/ /etc/skel/examples/
COPY classroom-users get-kit /usr/local/bin/
COPY 10_classroom /etc/cont-init.d/10_classroom
COPY sync-service/run /etc/services.d/classroom-sync/run
COPY kit/ /opt/classroom/kit/
RUN chmod +x /usr/local/bin/classroom-users /usr/local/bin/get-kit /etc/cont-init.d/10_classroom /etc/services.d/classroom-sync/run \
    && chmod 644 /etc/rstudio/rserver.conf /etc/rstudio/rsession.conf
