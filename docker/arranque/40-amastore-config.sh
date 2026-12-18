#!/bin/sh
# Genera config.js de la tienda y del panel a partir de las variables del contenedor,
# para no tener que volver a compilar cuando cambia un dominio.
# La imagen oficial de Nginx ejecuta los scripts de /docker-entrypoint.d/ antes de arrancar.
#
#   API_URL     URL de la API, con /api/v1 (obligatoria en produccion)
#   TIENDA_URL  URL de la tienda (por defecto "/": mismo dominio)
#   PANEL_URL   URL del panel (por defecto "/panel/": mismo dominio)
set -eu

# Escapa \ y " para que el valor quede bien dentro de una cadena de JavaScript
texto() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

if [ -z "${API_URL:-}" ]; then
    echo "[amastore] AVISO: falta API_URL; la web usara la URL de la API con la que se compilo." >&2
fi

contenido="window.__AMASTORE_CONFIG__ = {
  apiUrl: \"$(texto "${API_URL:-}")\",
  tiendaUrl: \"$(texto "${TIENDA_URL:-}")\",
  panelUrl: \"$(texto "${PANEL_URL:-}")\",
}"

for destino in /usr/share/nginx/html/config.js /usr/share/nginx/html/panel/config.js; do
    printf '%s\n' "$contenido" > "$destino"
done

echo "[amastore] config.js generado (API_URL=${API_URL:-sin definir})"
