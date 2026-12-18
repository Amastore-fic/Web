// Configuracion que se puede cambiar SIN volver a compilar.
//
// En produccion el contenedor de Nginx genera config.js al arrancar, a partir de sus
// variables de entorno (API_URL, TIENDA_URL, PANEL_URL; ver docker/arranque/). Asi la
// misma imagen sirve para cualquier dominio. index.html lo carga antes que la app y
// deja los valores en window.__AMASTORE_CONFIG__.
//
// Prioridad: config.js > variable VITE_ del .env al compilar > valor por defecto.

const enTiempoDeEjecucion = (typeof window !== 'undefined' && window.__AMASTORE_CONFIG__) || {}

export function configuracion(clave, valorAlCompilar, porDefecto) {
  const valor = enTiempoDeEjecucion[clave]
  if (typeof valor === 'string' && valor.trim() !== '') return valor.trim()
  return valorAlCompilar || porDefecto
}
