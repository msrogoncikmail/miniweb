#!/bin/sh
# Runs automatically at container start (nginx image executes /docker-entrypoint.d/*.sh).
# Substitutes pod/node info from the downward API into the served page, so a refresh
# shows which pod/node answered — a simple, visible demonstration of load-balancing.
set -e
html=/usr/share/nginx/html/index.html
sed -i \
  -e "s/__POD_NAME__/${POD_NAME:-unknown}/g" \
  -e "s/__NODE_NAME__/${NODE_NAME:-unknown}/g" \
  "$html"
