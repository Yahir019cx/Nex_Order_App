# NexOrder Pro — instrucciones de continuidad

## Contexto obligatorio

Antes de trabajar, leer [contexto del producto](docs/PROJECT_CONTEXT.md),
[arquitectura](docs/ARCHITECTURE.md) y [estado y pendientes](docs/ROADMAP.md).
Para cambios de datos u operación, consultar también [modelos](docs/DATABASE.md)
y [reglas de negocio](docs/BUSINESS_RULES.md). Comprobar siempre el código y Git:
estos documentos son memoria del proyecto, no sustituyen la implementación.

NexOrder Pro pertenece a SENVIA (Systems + Engineering + Vision). El repositorio
actual contiene exclusivamente Flutter/Dart y su documentación. El backend .NET
está separado en la carpeta hermana `../NexOrder-WS` y el repositorio
`https://github.com/Yahir019cx/NexOrder-WS`. No volver a mezclar front y backend.
La dirección vigente (2026-12-08) es backend .NET moderno y SQL Server **nuevo
desde cero**, sin revisar, reutilizar o migrar NestJS/esquemas anteriores como paso
previo. La base `NexOrderPro` existe en SQLEXPRESS local; ya hay API HTTPS/JWT,
sesiones revocables y login Flutter conectado. Multi-tenant y operación siguen pendientes.
Restaurant es el proyecto histórico de ChatGPT, no un backend confirmado.

## Forma de trabajar

- El usuario revisa la interfaz personalmente. No tomar control del escritorio:
  no usar Computer Use, ni activar, abrir, cerrar o manejar ventanas para validar.
  Trabajar con archivos, análisis y pruebas automatizadas; entregar capturas de
  renderizado cuando ayuden. No arrancar procesos interactivos por iniciativa.

- Responder y mantener documentación en español. Las instrucciones actuales del
  usuario prevalecen sobre acuerdos históricos y propuestas de asistentes.
- Revisar `git status --short` y los cambios actuales antes de editar. Conservar
  cambios ajenos. No hacer commits, pushes ni publicaciones sin autorización.
- El encargo inicial fue documental; el usuario autorizó el 2026-12-08 conectar a
  SQL local, crear la BD y comenzar el backend. Se entregó base de identidad y
  aprovisionamiento. No ampliar a ventas/licenciamiento u otros módulos.
- Distinguir **implementado en código**, **planeado por el usuario**,
  **histórico no verificado** y **propuesto**. Un botón o un mock no demuestra una
  integración. No llamar completo al POS mientras no cierre el ciclo operativo.
- No inventar endpoints, tablas, SP, contratos API o repositorios. Registrar la
  dependencia externa y su evidencia; no explorar otros repos sin necesidad.
- No copiar credenciales, tokens, contraseñas, archivos de entorno ni datos de
  clientes a documentación, logs o ejemplos. Redactar valores sensibles.
- Evitar dependencias innecesarias, refactorizaciones amplias y nuevas capas sin
  necesidad concreta. No cambiar arquitectura por iniciativa propia.
- Actualizar los documentos afectados tras trabajo relevante; conservar acuerdos,
  fecha, evidencia y límites. No duplicar la misma especificación entre archivos.
- Diseñar desde el inicio para comercialización y producción. Entregas pequeñas
  reducen alcance funcional, nunca justifican rebajar seguridad o calidad por ser
  una primera API, local o un prototipo. Elegir JWT/sesiones por requisitos y riesgos.
- Alcance inmediato: alta de admins exclusivamente por SQL y autenticación desde
  Flutter. Licenciamiento aplazado hasta el final del proyecto, sin implementación
  ni dependencias de activación en el login actual.
- Autenticación: `lib/core/auth` controla sesión; `AuthGate` protege inicio y ruta
  `/dashboard`. No restaurar navegación directa a AppShell ni guardar passwords.
  Refresh solo en almacenamiento protegido del SO; access token solo en memoria.
  Puerto acordado 7243; no cambiarlo por colisiones sin instrucción del usuario.
- Despliegue acordado: PC del POS hospeda backend y SQL Server; caja y tablets
  operan por red local sin depender de internet. La nube se contempla para respaldos,
  fuera del flujo transaccional. Túnel remoto es opcional y no debe interponerse
  entre dispositivos que están en la LAN ni ser requisito del login.

## Convenciones reales que conservar

- `lib/core/models`: modelos compartidos; `lib/core/theme`: colores y tipografías.
- Backend separado `../NexOrder-WS`: .NET 10, SQL y herramientas; leer su `AGENTS.md`
  y `README.md` antes de trabajar allí. No agregar código .NET a este repositorio.
  Base `NexOrderPro`; schemas `core`, `security`, `infra`; tablas `XINT_`,
  procedimientos `xsp_XINT_`. No alterar otras bases ni usar sysadmin para la API.
  PasswordHasher Identity V3 incluye salt dentro del hash; no crear salting casero.
- `lib/features/Auth`: login (mayúscula existente; respetar rutas en sistemas
  sensibles a mayúsculas). `features/dashboard/admin/screens` y `widgets` por módulo.
- Dart: archivos `snake_case`, clases `UpperCamelCase`, miembros `lowerCamelCase`,
  privados con `_`, widgets con `const` cuando corresponda y callbacks explícitos.
- Estado actual: `StatefulWidget`/`setState`, listas locales, modelos con campos
  `final` y `copyWith` donde existe. No introducir un gestor de estado por defecto.
- Mantener Material 3 oscuro, acento `#A38162`, Outfit para títulos, Manrope para
  texto y Lucide para iconos. Reutilizar `AppColors` y `AppTextStyles`.
- Login visual aprobado el 2026-12-09: composición de `assets/login/REF_VISUAL.png`
  (solo referencia, no fondo). Paleta/recursos en `features/Auth/login_visuals.dart`,
  selector sol/luna y geometría común en ambos temas. No simplificar la escena ni
  sustituir marca oficial. Fuentes Outfit/Manrope empaquetadas, sin descarga runtime.
  Windows: `NexOrderPro.exe`, título NexOrder Pro y `assets/brand/icono_windows.ico`.
- El usuario quiere iniciar la API con F5 en Visual Studio, no que el agente la
  levante por fuera como sustituto. El fallo SelfHostWebServer se resolvió al
  regenerar caché local de VS conservando copia (ROADMAP); F5 confirmado por usuario.
- Lucide usa ahora `lucide_icons_flutter` (misma familia): el paquete anterior
  extendía IconData final e impedía compilar con el SDK instalado. No tocar Pub Cache.
- El rediseño interior con identidad oficial SENVIA fue autorizado el 2026-12-09.
  Usar la marca de assets/brand; eliminar identidad provisional. Conservar el nombre
  y datos existentes del negocio de demostración, sin inventar otros.
- Interior: `core/theme/design_system.dart` contiene AppPalette/AppTheme/AppMetrics;
  consumir `context.colors`, nunca AppColors estático ni colores fijos en módulos.
  `core/widgets/pos_components.dart` centraliza superficies, estados, acciones y
  controles de diálogo. `ThemeScope` comparte la preferencia entre login e interior.
  Paleta exacta y límites de la entrega en docs/ARCHITECTURE.md y docs/ROADMAP.md.
- El historial reciente del usuario favorece Flutter nativo Windows para caja;
  no asumir un administrador Nuxt/React ni que web y móvil estén validados.

## Validación y seguridad de implementación futura

- SDK declarado: Dart `^3.11.0`; respetar `pubspec.lock`. Usar las dependencias
  existentes antes de añadir otras. No usar `pub upgrade` como solución rutinaria.
- Comprobar entorno con `flutter --version`. Analizar con `flutter analyze`;
  `--no-pub` permite revisar sin resolver dependencias. Si la caché no resuelve,
  informar la causa y no confundir errores derivados con defectos independientes.
- En esta revisión, `.dart_tool/package_config.json` inicialmente apuntaba a una
  caché no disponible. Cambios concurrentes repararon la resolución y el análisis
  final pasó. Si reaparece, resolver las dependencias declaradas con `flutter pub get`
  y revisar el lockfile; no versionar `.dart_tool`. Ver registro en `docs/ROADMAP.md`.
- Probar los flujos afectados con pruebas útiles de reglas, widgets o integración.
  Hay pruebas Dart de autenticación y xUnit/SQL/HTTP en el backend. Integraciones
  SQL opt-in con rollback. No añadir tests que solo repitan código.
- Una carpeta de plataforma o un build antiguo no demuestra compatibilidad.
  Registrar qué plataforma, flujo y comando se probaron realmente.
- Para futura API, autorización y tenant deben validarse en servidor. Un flag
  `isAdmin`, una ruta oculta o un rol mostrado en pantalla no protegen operaciones.
- Para futuras ventas/pagos/impresión, contemplar precisión monetaria, transacciones,
  concurrencia, idempotencia y auditoría en la medida necesaria para el flujo.

Última revisión: 2026-12-09; base Git `d4a7ef4` más cambios locales sin commit.
