# NexOrder Pro — Flutter

Frontend de NexOrder Pro (SENVIA). Backend independiente:
[NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS), carpeta hermana local.
No colocar código .NET ni migraciones SQL dentro de este repositorio.

## Ejecutar en Windows

1. Iniciar SQL Server SQLEXPRESS y el backend: en Visual Studio abrir
   `NexOrder-WS/NexOrder.slnx`, elegir **NexOrder.Api** como proyecto de inicio y F5.
   API: `https://localhost:7243/health`. También se puede ejecutar desde la carpeta
   del backend con `dotnet run --project src/NexOrder.Api -c Release`.
2. Desde esta carpeta:

```powershell
flutter pub get
flutter run -d windows
```

3. Iniciar sesión con el administrador aprovisionado mediante SQL. No hay password
   predeterminado ni alta de Admin desde la aplicación. No compartir la contraseña
   por chat; se transmite por HTTPS y no se guarda en el dispositivo.

El setup del backend genera `tls.cer` público en el perfil local de NexOrderWS.
El cliente Windows localhost lo añade al contexto de confianza TLS, conservando
validación de nombre/vigencia; no acepta certificados arbitrarios. Para otros
entornos la URL y CA se configuran explícitamente mediante `NEXORDER_API_URL` y
`NEXORDER_CA_FILE` (`--dart-define`). LAN/tablets todavía no están validados:
requieren escucha/certificado de servidor y red configurados.

Login, sesión y permisos de Admin ya consumen API. Mesas, productos, inventario,
usuarios y caja todavía usan datos de demostración; un CRUD visual no guarda SQL.

## Verificar

El login reproduce la composición de `assets/login/REF_VISUAL.png`, que no se
incluye en el bundle ni se utiliza como fondo. El botón de sol/luna de la esquina
superior derecha alterna ambos temas sin vaciar el formulario. Inicialmente sigue
el tema del sistema; la elección manual se comparte con el interior durante la ejecución.
Se usan fuentes locales Outfit/Manrope (licencias en `assets/fonts`) y los recursos
oficiales de marca. Ejecutable Windows: `NexOrderPro.exe`, título **NexOrder Pro**.

```powershell
flutter analyze --no-pub
flutter test
dart run tool/check_auth_connection.dart
flutter build windows --debug
```

El chequeo de conexión exige la API iniciada; comprueba HTTPS, salud 200 y rechazo
401 sin sesión, sin enviar contraseñas. El controlador tiene 10 pruebas de login,
restauración/renovación, permisos y cierre, incluido logout durante refresh.
Además hay dos pruebas de widgets del login: ambos temas en seis tamaños,
validación, visibilidad de contraseña y cambio de tema conservando el usuario.
El interior incluye pruebas de módulos en Dark/Light y cuatro resoluciones,
filtros, formularios, cantidades de inventario, sidebar y cambio de tema.
El sistema visual se documenta en [ARCHITECTURE.md](docs/ARCHITECTURE.md).

El backend conserva su contrato y sus 14 pruebas .NET/SQL/HTTP en su propio repo.
Para continuidad consultar [AGENTS.md](AGENTS.md) y [docs/PROJECT_CONTEXT.md](docs/PROJECT_CONTEXT.md).
