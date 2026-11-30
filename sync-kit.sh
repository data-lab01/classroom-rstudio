#!/usr/bin/env bash
# Maintainer helper: copy the deployment kit into rstudio/kit/ before building the image.
set -e; cd "$(dirname "$0")"
rm -rf rstudio/kit && mkdir -p rstudio/kit
cp -r docker-compose.yml Caddyfile .env.example install.sh manage.sh README.md LICENSE branding rstudio/kit/
echo "rstudio/kit/ updated"
