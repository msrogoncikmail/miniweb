# Small static site served by nginx.
# Pinned base for reproducible, scannable builds (Trivy scans this image later).
FROM nginx:1.27-alpine

LABEL org.opencontainers.image.source="https://github.com/msrogoncikmail/miniweb" \
      org.opencontainers.image.title="miniweb" \
      org.opencontainers.image.description="k8lab demo static site on nginx"

# The page (with __POD_NAME__/__NODE_NAME__ placeholders)...
COPY src/index.html /usr/share/nginx/html/index.html
# ...and the startup hook that fills those in from the downward API.
COPY docker-entrypoint.d/40-render-podinfo.sh /docker-entrypoint.d/40-render-podinfo.sh
RUN chmod +x /docker-entrypoint.d/40-render-podinfo.sh

EXPOSE 80
