# Imagen de produccion: compila tienda y panel y los sirve con Nginx.
#   tienda -> /
#   panel  -> /panel/
#
#   docker build -t comprasegura/web .
#   docker run -p 8080:80 -e API_URL=https://api.mi-dominio/api/v1 comprasegura/web
#
# La URL de la API se da al ARRANCAR con API_URL (no hace falta recompilar).

# Etapa de compilacion
FROM node:22-alpine AS compilacion

WORKDIR /web

# Primero solo los package*.json para aprovechar la cache de Docker:
# si no cambian las dependencias, no se vuelve a ejecutar npm ci
COPY tienda/package.json tienda/package-lock.json ./tienda/
COPY panel/package.json panel/package-lock.json ./panel/
RUN cd tienda && npm ci --no-audit --no-fund \
    && cd ../panel && npm ci --no-audit --no-fund

COPY shared ./shared
COPY tienda ./tienda
COPY panel ./panel

# Valor de respaldo que queda en el JavaScript si el contenedor arranca sin API_URL
ARG VITE_API_URL=http://localhost:8000/api/v1
ENV VITE_API_URL=$VITE_API_URL

RUN cd tienda && npm run build \
    && cd ../panel && npm run build

# Etapa final: solo Nginx y los archivos compilados
FROM nginx:1.27-alpine AS produccion

# La imagen de Nginx convierte las plantillas de /etc/nginx/templates en conf.d/ al
# arrancar; el filtro limita el reemplazo a PORT
COPY docker/nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY docker/arranque/40-amastore-config.sh /docker-entrypoint.d/40-amastore-config.sh
# Por si el archivo llega con fin de linea de Windows (CRLF), que rompe el script
RUN sed -i 's/\r$//' /docker-entrypoint.d/40-amastore-config.sh \
    && chmod +x /docker-entrypoint.d/40-amastore-config.sh \
    && rm -f /etc/nginx/conf.d/default.conf

COPY --from=compilacion /web/tienda/dist /usr/share/nginx/html
COPY --from=compilacion /web/panel/dist /usr/share/nginx/html/panel

# API_URL, TIENDA_URL y PANEL_URL se leen al arrancar (docker/arranque/40-amastore-config.sh):
# la misma imagen sirve para cualquier dominio sin volver a compilar
ENV PORT=80 \
    NGINX_ENVSUBST_FILTER=^PORT$ \
    API_URL= \
    TIENDA_URL= \
    PANEL_URL=

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO /dev/null "http://127.0.0.1:${PORT}/" || exit 1
