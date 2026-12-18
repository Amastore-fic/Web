import { crearClienteApi } from '@shared/api/cliente'
import { crearSesion } from '@shared/sesion/sesion'
import { configuracion } from '@shared/utilidades/configuracion'

export const sesion = crearSesion('tienda')

export const api = crearClienteApi({
  // En produccion la da config.js (API_URL del contenedor); sin nada, la API local de Docker
  baseUrl: configuracion('apiUrl', import.meta.env.VITE_API_URL, 'http://localhost:8000/api/v1'),
  sesion,
  alNoAutenticado: () => window.location.assign('/login'),
})
