# CampusTareas · Examen práctico Flutter y Docker

- **Estudiante:** Jaim Adiel Mariño Lesano
- **Variante:** sin tarjeta asignada (el docente no entregó tarjeta; se usó el puerto **3001**).
  Cambio visual en `TareaTile`: cada tarea se muestra en un `Card`; las completadas aparecen
  tachadas y en gris, y las vencidas (fecha anterior a hoy y sin completar) en rojo con ícono
  de alerta (ver `evidencias/parte2_variante.png`).

## 1. Levantar el backend (API + PostgreSQL)

Desde la raíz del repositorio:

```bash
docker compose up -d --build
```

Comprobar que responde (debe devolver la lista de tareas):

```bash
curl -s http://localhost:3001/v1/tareas
```

- `db`: postgres:17-alpine (usuario `app`, base `campus`) con healthcheck `pg_isready`,
  volumen con nombre `datos_marino` y script inicial `db/init/01-datos.sql`.
- `api`: imagen propia (`api/Dockerfile`: node:24-alpine, `npm ci --omit=dev`, usuario `node`),
  `DATABASE_URL` apunta al servicio `db` por su nombre, arranca solo cuando `db` está healthy
  y se publica en `3001:3000`.

## 2. Ejecutar la app Flutter

Con el emulador Android abierto:

```bash
cd app
flutter pub get
flutter test
flutter run --dart-define=API_URL=http://10.0.2.2:3001
```

La URL de la API no está escrita en el código: se lee con `String.fromEnvironment('API_URL')`
en `lib/config.dart`. En un teléfono físico, reemplazar `10.0.2.2` por la IP local del computador.

## 3. Persistencia

Creé una tarea con `curl -X POST`, ejecuté `docker compose down` y luego `docker compose up -d`,
y la tarea seguía en la lista porque los datos viven en el volumen `datos_marino`
(ver `evidencias/parte1.txt`).

## Evidencias (`evidencias/`)

| Archivo | Contenido |
|---|---|
| `parte1.txt` | `docker compose ps`, tareas iniciales, usuario no root (`node`) y prueba de persistencia |
| `parte2_tests_antes.txt` | `flutter test` antes de resolver los TODO (fallan) |
| `parte2_tests_modelo.txt` | pruebas del modelo (TODO 1 y 2) pasando |
| `parte2_tests.txt` | las 8 pruebas pasando (TODO 1 a 4) |
| `parte2_dispositivo.txt` | emulador usado |
| `parte2_lista.png` | app mostrando la lista de tareas |
| `parte2_error.png` | estado de error con botón «Reintentar» (API detenida) |
| `parte2_api_reiniciada.txt` | API levantada de nuevo |
| `parte2_reintentar_ok.png` | lista recuperada tras pulsar «Reintentar» |
| `formulario_nueva_tarea.png` | formulario de nueva tarea con fecha de entrega |
| `lista_con_tarea_app.png` | lista con la tarea creada desde el emulador |
| `parte3.txt` | `curl` a la API mostrando la tarea creada desde la app |
| `parte2_variante_tarjetas.png` | variante: tareas en tarjetas |
| `parte2_variante.png` | variante: tarea completada tachada y en gris |