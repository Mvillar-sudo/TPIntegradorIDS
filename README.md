# TPIntegradorIDS

Sistema de turnos médicos con check-in por QR (Centro Médico Salud Integral).
Backend y frontend en Flask, base de datos MySQL con SQL escrito a mano (sin ORM).

## Cómo correr el backend

1. Crear el entorno e instalar dependencias (desde la carpeta principal): `source init.sh`
2. Copiar `.env.example` como `.env` y completar los valores (base de datos, `JWT_SECRET_KEY`, mail).
3. Crear la base con los datos de prueba: `mysql -u TU_USUARIO -p -e "DROP DATABASE IF EXISTS centro_medico; CREATE DATABASE centro_medico;" && mysql -u TU_USUARIO -p centro_medico < database/schema.sql && mysql -u TU_USUARIO -p centro_medico < database/seeds.sql`
4. Arrancar: `cd backend && python3 app.py` (queda en http://127.0.0.1:5000)

## Cómo correr el frontend

1. Activar el entorno virtual: `source .venv/bin/activate`
2. Asegurarse de tener el backend corriendo en paralelo en http://127.0.0.1:5000 (el frontend consume su API vía `BACKEND_URL`).
3. Arrancar el servidor del frontend: `cd frontend && python3 app.py` (queda en http://127.0.0.1:3000)
4. Ingresar desde el navegador a: [http://127.0.0.1:3000](http://127.0.0.1:3000)

### Pruebas en el frontend:
- **Iniciar sesión**: Ir a `/login` con cualquiera de los usuarios de prueba (contraseña: `Prueba1234`).
- **Check-in y Sala de espera**: Iniciar sesión como recepcionista (`recepcionista@test.com`) o admin (`admin@test.com`) e ingresar a `/recepcion/`.
  - Códigos QR de prueba para registrar llegada: `qr_valido_123` y `qr_confirmado_456`.
- **Reservar un turno**: usar `paciente3@test.com`, que no tiene turnos (`paciente1@test.com` y `paciente2@test.com` ya tienen uno activo con cada médico y el sistema no deja reservar un segundo turno activo con el mismo médico). Los seeds dejan 6 turnos disponibles para mañana y pasado; `medico1@test.com` y `medico2@test.com` tienen uno a las 09:00 de mañana, para probar el solapamiento de horario.

- **Escáner de QR con la cámara** (recepción): el navegador solo deja usar la cámara si el frontend se abre desde `http://127.0.0.1:3000`, `localhost` o `https`. Desde otra dirección (por ejemplo la IP de la compu, abierta desde un celular) la cámara se bloquea y hay que cargar el código a mano.

## Usuarios de prueba

Los carga `database/seeds.sql`. Todos tienen la contraseña `Prueba1234`. **Solo para desarrollo:** no usar estos usuarios en un despliegue real.

| Email | Rol |
|---|---|
| admin@test.com | admin |
| recepcionista@test.com | recepcionista |
| medico1@test.com | médico (Cardiología) |
| medico2@test.com | médico (Dermatología) |
| medico3@test.com | médico (Pediatría) |
| medico4@test.com | médico (Traumatología) |
| paciente1@test.com | paciente |
| paciente2@test.com | paciente (tiene turnos con los dos médicos) |
| paciente3@test.com | paciente (sin turnos: sirve para probar la reserva) |

Para loguearse: `POST /api/v1/auth/login` con `{"email": "...", "password": "Prueba1234"}`. Devuelve un token que se manda en el encabezado `Authorization: Bearer <token>`.

## Fecha y hora

Todo el sistema trabaja en hora de Argentina (GMT-3). Las fechas se guardan en un único campo `DATETIME` sin zona horaria y el backend las compara con `tiempo.obtener_ahora_gmt3()`, así que no depende de la zona horaria de la computadora o del servidor.

## Librerías de terceros

- **jsQR** 1.4.0 (licencia Apache 2.0): lee el código QR con la cámara en la pantalla de recepción. Está copiada en `frontend/static/js/jsQR.js` y su licencia en `frontend/static/js/jsQR.LICENSE.txt`.

## Probar el escáner de QR desde el celular

La cámara del navegador solo funciona con `localhost` o con `https`, así que desde el celular
hay que abrir el frontend a través de un túnel https. Con Cloudflare Quick Tunnel
(no necesita cuenta):

1. Levantar el backend y el frontend (puerto 3000).
2. En otra terminal: `cloudflared tunnel --url http://localhost:3000`
3. Abrir en el celular la dirección `https://...trycloudflare.com` que imprime.
4. Iniciar sesión como recepcionista, ir a check-in y tocar "Escanear con la cámara".

La dirección cambia cada vez y es pública mientras el túnel esté abierto: usarla solo
para pruebas, con los usuarios de prueba, y cerrarla con Ctrl + C.
Los turnos de prueba (seeds) tienen fecha relativa a la hora de carga: para probar el check-in,
recargar la base justo antes (entra en la ventana de -30/+15 minutos).
