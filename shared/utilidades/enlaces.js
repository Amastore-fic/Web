// Direcciones para pasar de la tienda al panel y de vuelta.
// En produccion comparten dominio (tienda en "/", panel en "/panel/");
// en desarrollo cada app corre en su propio puerto (5173 y 5174).
// Se pueden cambiar con VITE_TIENDA_URL y VITE_PANEL_URL en el .env de cada app, o sin
// compilar con TIENDA_URL y PANEL_URL del contenedor (ver configuracion.js).

import { configuracion } from './configuracion'

const enDesarrollo = import.meta.env.DEV

const conDiagonalFinal = (url) => (url.endsWith('/') ? url : `${url}/`)

export const URL_TIENDA = conDiagonalFinal(
  configuracion(
    'tiendaUrl',
    import.meta.env.VITE_TIENDA_URL,
    enDesarrollo ? 'http://localhost:5173/' : '/'
  )
)

export const URL_PANEL = conDiagonalFinal(
  configuracion(
    'panelUrl',
    import.meta.env.VITE_PANEL_URL,
    enDesarrollo ? 'http://localhost:5174/panel/' : '/panel/'
  )
)

export const URL_REGISTRO_VENDEDOR = `${URL_PANEL}registro`
