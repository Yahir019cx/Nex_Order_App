# Arquitectura técnica real

Revisión: 2026-12-01. Base: `d4a7ef4`. Este documento describe el checkout,
no la arquitectura conceptual completa de NexOrder Pro.

## Design System del interior — 2026-12-09

Dirección aprobada: apariencia de SaaS premium y operación de POS. Superficies
sobrias, contraste, controles legibles y champagne reservado a acentos/selección.

| Token | Dark | Light |
| --- | --- | --- |
| Fondo | #0E0E10 | #F5F5F6 |
| Sidebar | #171719 | #FFFFFF |
| Superficie | #1D1D20 | #FFFFFF |
| Borde | #2C2C30 | #E4E4E7 |
| Acento | #D6B689 | #9A6D36 |
| Texto | #F7F3EA | #202024 |

- `core/theme/design_system.dart`: ThemeExtension AppPalette, AppTheme y métricas.
  Éxito, información, alerta y peligro tienen variantes para ambos temas; mesas
  disponibles verdes, ocupadas azules y cuenta pedida ámbar, siempre con texto.
- AppTextStyles conserva Outfit/Manrope locales; sin color implícito oscuro, los
  estilos heredan el tema. AppMetrics: base 8, página 24, radio 10, controles 44 y
  transición 180 ms. AppTheme centraliza botones, inputs, menús, diálogos, tablas,
  tooltips, snackbars y estados de interacción. El interior no usa Color hex inline.
- `core/widgets/pos_components.dart`: PosSurface, StatusChip, PosActions,
  SectionHeading, PosEmptyState y controles/viewport de diálogos reutilizables.
- ThemeScope y el estado visual de NexOrderApp comparten claro/oscuro entre login,
  shell y overlays. Se sigue el sistema hasta selección manual; sin persistencia
  entre ejecuciones. No se introdujo dependencia ni gestor de estado adicional.
- Sidebar 228/72, marca oficial, dos grupos, selección tenue e indicador lateral;
  tooltips contraído y ajuste automático bajo 1000 px. Cada fila centra icono/texto
  en 44 px y reserva un espacio uniforme al icono, también durante selección.
- Header 64 px con establecimiento/sección, notificaciones y menú del operador;
  popup nativo y selector de tema. Se conservan las notificaciones de demo.
- Mesas usa grid adaptativo y tarjetas compactas. Selector de productos con altura
  estable; bajo 900 px del área de contenido se alternan selector y detalle.
  Productos/inventario conservan búsqueda, categorías y callbacks, con tarjetas y
  menús secundarios comunes. Usuarios conserva agrupación por rol con grid adaptable.
  Caja conserva filtro/fechas, totales y desglose en una composición neutral.
- Formularios y confirmaciones usan el tema. Los formularios largos admiten scroll.
  No hay implementación de paginación nueva: no existía en estos módulos.

No se cambiaron contratos, autenticación, permisos, reglas, listas de demo ni IDs
de navegación. AuthGate conserva sus decisiones y callbacks; solo se adaptaron
los colores de carga/desconexión. Inicio, corte y configuración siguen pendientes
funcionalmente y muestran el mismo estado de desarrollo, ahora con estilo común.

## Login visual vigente — 2026-12-09

Esta sección sustituye la descripción histórica del login en tarjeta. Pantalla
completa con plano de composición 1724×912, escalado uniforme mediante FittedBox;
ventanas inferiores a 960×580 permiten desplazamiento. El fondo ocupa toda el área.
`features/Auth/login_visuals.dart` centraliza paleta y recursos; `LoginBackdrop`
traza curvas, gradientes y halos con CustomPainter. `LoginBrandPanel` combina los
assets oficiales y la ilustración operativa entregada por el usuario (el recorte
incluye bases, conexiones y puntos luminosos). No se renderiza REF_VISUAL.png.
Por ajuste posterior del usuario, el wordmark oficial se muestra completo en una
línea («NexOrder PRO») y la firma POWERED BY SENVIA usa 12 px en el plano de diseño.

Dark y Light comparten geometría y arte, con adaptación cromática. Selector
sol/luna visible; estado exclusivamente visual en LoginScreen, sin modificar
AuthController, AuthGate, servicios ni contratos. Inicio según tema del sistema;
preferencia manual compartida mediante ThemeScope durante la ejecución. Se conserva el formulario
real, sus validaciones, carga, errores y ocultación de contraseña.

AppTextStyles utiliza fuentes locales Outfit/Manrope con licencia OFL incluida;
ya no solicita fuentes por red. Windows usa el ICO oficial y nombre de ventana
NexOrder Pro; BINARY_NAME ahora NexOrderPro. La compilación genera NexOrderPro.exe.
La composición cinematográfica del login permanece separada del estilo operativo
del interior descrito arriba.

## Despliegue acordado para el backend nuevo — 2026-12-08

Esta sección es **dirección aprobada, todavía no implementada**. Los apartados de
código posteriores describen la base Flutter existente.

- La PC Windows del punto de venta hospedará la API .NET y SQL Server locales.
- Flutter de caja y los dispositivos de meseros consumen la API; los clientes no
  se conectan directamente a SQL. La base operativa central reside en ese negocio.
- El tráfico operativo permanece en LAN aunque haya internet; autenticación,
  renovación de sesión y autorización deben funcionar sin consultar servicios cloud.
- Propuesta de hospedaje: backend como servicio de Windows independiente de Flutter,
  inicio automático y recuperación configurada; cerrar Flutter no apaga el servidor.
- Recomendaciones de red: servidor por Ethernet, dirección estable por reserva DHCP
  o configuración administrada, HTTPS con certificados confiables para los clientes
  y firewall limitado a los dispositivos/redes autorizados. No publicar SQL Server.
- La nube se contempla para respaldos fuera del equipo. Propuesta: respaldo nativo
  SQL Server, cifrado, copia local y transferencia con reintentos en segundo plano;
  su fallo no bloquea ventas. Definir retención, pérdida de datos tolerable y pruebas
  de restauración antes de distribuir. No copiar archivos activos de BD como backup.
- Un túnel/VPN queda como opción de acceso externo, no como ruta para las tablets
  que ya están en la LAN. No se ha elegido proveedor ni autorizado su instalación.
- Caída de internet no equivale a caída de Wi-Fi o de la PC servidor. Si un cliente
  pierde la LAN no puede confirmar operaciones con el servidor. Si cae la PC del
  POS, cae el servicio central: contemplar alimentación protegida y recuperación.
- JWT no requiere internet: verificación y renovación se atienden localmente.
  Diseño exacto de emisión, almacenamiento, revocación y claves aún pendiente.

Fuentes: [servicio Windows](https://learn.microsoft.com/en-us/aspnet/core/host-and-deploy/windows-service?view=aspnetcore-10.0),
[respaldos SQL Server](https://learn.microsoft.com/en-us/sql/relational-databases/backup-restore/backup-overview-sql-server?view=sql-server-ver17).

## Base .NET implementada — 2026-12-08

`../NexOrder-WS/NexOrder.slnx` contiene `src/NexOrder.Identity` (normalización/hasher),
`tools/NexOrder.AdminProvisioner` (alta mediante SQL directo) y
`tests/NexOrder.Identity.Tests` (xUnit). .NET 10, SDK probado 10.0.401,
SqlClient 8.0.0; lockfiles NuGet y fuentes acotadas al directorio del backend.
No se creó aún API HTTP, host de servicio, JWT ni conexión de Flutter.

Se creó `NexOrderPro` con identidad SQL y roles de base separados para ejecución
y mantenimiento. Cinco tablas, dos SP y tres migraciones registradas. No existe
cuenta de servicio asignada, administrador real ni password por defecto.
Instrucciones en [README de NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS/blob/main/README.md), esquema en
[DATABASE.md](DATABASE.md). El código Flutter conserva su estado de demo.

## Autenticación conectada — actualización 2026-12-09

La implementación actual sustituye el login puramente visual descrito en los
apartados históricos posteriores. `main.dart` compone `AuthScope` y `AuthGate`;
`/dashboard` también resuelve a AuthGate, nunca directamente a AppShell.

- `core/auth/auth_api.dart`: contrato HTTPS con http.Client, sin redirecciones de
  credenciales, timeout y errores sanitizados. Base configurable con `NEXORDER_API_URL`,
  por defecto `https://localhost:7243`.
- `platform_client_io.dart`: validación TLS normal; en Windows localhost añade la
  copia pública `tls.cer` del setup local al contexto de confianza. CA configurable
  mediante `NEXORDER_CA_FILE`; no usa badCertificateCallback.
- `session_vault.dart`: flutter_secure_storage, refresh únicamente, almacenamiento
  separado por origen del servidor y escrituras serializadas. Access/password no
  se guardan en disco. Cola protegida para revocaciones pendientes de logout.
- `auth_controller.dart`: login/restauración/renovación serializada, rechazo a roles
  ajenos a Admin, validación de permiso en servidor, descarte de respuestas tardías
  después de logout, reconexión y cierre por 10 minutos sin interacción.
- `AuthGate`: cubre el contenido mientras se restaura sesión, exige autorización y
  bloquea operación si falla la verificación con el servidor. El resto del shell
  sigue en estado de demo; no hay servicios de catálogo o ventas conectados.

La API separada valida JWT y consulta sesión SQL en cada petición protegida;
issuer/audience/firma/vigencia/rol no se deciden en Flutter. La PC debe ejecutar la
API además de SQL. Las condiciones de escucha LAN y cuenta del servicio siguen por
configurar; no se abrieron puertos ni túneles. Módulos de mesero/cajero aún sin UI propia.

Nuevas dependencias necesarias: `http`, `flutter_secure_storage` y reemplazo de
Lucide antiguo por `lucide_icons_flutter` compatible con IconData final. Se conservaron
acento y tipografías; Google Fonts sigue sin assets locales y se debe resolver antes
de distribuir una instalación nueva completamente sin internet.

Pruebas y comandos de arranque en README de cada repositorio.

## Tecnologías de la revisión inicial de Flutter

| Elemento | Evidencia |
| --- | --- |
| Aplicación Flutter/Dart | `pubspec.yaml`, `lib/main.dart` |
| Dart requerido | `^3.11.0`; lockfile `>=3.11.0 <4.0.0` |
| Flutter | SDK del entorno; lockfile exige `>=3.38.4`, sin versión exacta fijada mediante FVM |
| Versión de app | `1.0.0+1`, publicación Pub deshabilitada |
| UI | Material 3, esquema oscuro, `AppColors`, `AppTextStyles` |
| `cupertino_icons` | Declarado `^1.0.8`; lockfile `1.0.9` |
| `google_fonts` | Declarado `^6.2.1`; lockfile `6.3.3`, Outfit/Manrope |
| `lucide_icons` | Declarado `^0.257.0`; lockfile `0.257.0` |
| Desarrollo | `flutter_test` del SDK y `flutter_lints ^6.0.0` |
| Estado | `StatefulWidget`, `setState`, callbacks; `ValueNotifier` en calendario |

`http`, `crypto` y `path_provider` aparecen como dependencias transitivas en el
lockfile. Su presencia no demuestra API propia, hashing de contraseñas ni
persistencia de negocio. No hay imports de cliente HTTP/API en `lib/`.

## Estructura

```text
lib/
  main.dart                         entrada, MaterialApp y tema global
  core/
    models/                         product, inventory, user, table, cashier
    theme/                          app_colors.dart, app_text_styles.dart
  features/
    Auth/                           LoginScreen y tres widgets de login
    dashboard/
      app_shell.dart                módulo activo y composición del shell
      widgets/                      sidebar y topbar
      admin/
        screens/                    home, tables, products, inventory, users, cashier
        widgets/
          tables/                   grid, tarjetas, filtros, diálogos y paneles
          products/                 tarjeta, formulario y barra de catálogo
          inventory/                tarjeta y formulario
          users/                    tarjeta y formulario
          cashier/                  resumen, filas, filtro y utilidades de fecha
android/, ios/, linux/, macos/, web/, windows/  hosts de plataforma Flutter
pubspec.yaml / pubspec.lock          declaraciones y resolución de paquetes
analysis_options.yaml               flutter_lints y configuración del analizador
.claude/settings.local.json         permiso local de herramienta, versionado
```

No hay capas `services`, `repositories`, DTO, cliente API, inyección de dependencias,
ORM, migraciones SQL, paquete NestJS o servidor en el árbol versionado. La estructura
es de presentación organizada por módulos, con datos mock junto a los modelos.
No corresponde afirmar que se implementa Clean Architecture, BLoC o MVVM.

Durante esta revisión aparecieron cambios concurrentes no realizados por este
encargo: el analizador ahora excluye carpetas de hosts y `build/`, y el lockfile
actualiza `matcher` a 0.12.20, `meta` a 1.19.0, `test_api` a 0.7.12 y `vector_math`
a 2.4.4. Los datos de Git anteriores se refieren al commit base; estos cambios
locales se conservaron. El análisis final pasó con la resolución de paquetes actual.

## Arranque, navegación y autorización

`main()` → `NexOrderApp` → `MaterialApp` → `LoginScreen`.
La ruta nombrada `/dashboard` crea `AppShell`. `/` corresponde al `home` del
MaterialApp. Login y logout usan `Navigator.pushReplacementNamed`.

El botón de login navega directamente: los campos no están conectados a un proceso
de validación o sesión. No hay tokens, refresh, almacenamiento seguro, guards ni
autorización. El texto «Admin» de la topbar es fijo. El cierre de sesión es navegación.

El shell mantiene `_activeId` e intercambia widgets por un `switch`:

| ID | Pantalla efectiva |
| --- | --- |
| `home` | `HomeScreen` («En desarrollo») |
| `tables` | `TablesScreen` |
| `products` | `ProductsScreen` |
| `inventory` | `InventoryScreen` |
| `users` | `UsersScreen` |
| `cashier` | `CashierScreen` |
| `cut`, `settings` | Fallback `HomeScreen`; solo cambian título y selección del menú |

No hay router por módulo ni conservación mediante `IndexedStack`. Al reemplazar
una pantalla por otra de tipo diferente se elimina su estado; al regresar se
recrean sus listas de demo. Una ruta accesible no implica una sesión válida.

## Datos y comunicación entre componentes

```text
initialMockProducts → copia local ProductsScreen → formularios → setState
initialMockInventory → copia local InventoryScreen → ajustes/formularios → setState
initialMockUsers → copia local UsersScreen → formularios → setState
mockTables → TablesScreen → copia de items de mesa seleccionada
initialMockProducts → ProductSelectorPanel → callback → items seleccionados
initialMockAccounts → CashierScreen → filtro por día/nombre → resumen/listado
```

El selector de productos no lee la copia modificada en Productos. Pausar, editar,
borrar o crear un producto en ese módulo no actualiza el selector de mesas. Los
consumos se agrupan por nombre, sin identificador de producto/venta, y se pierden
al volver a seleccionar mesa. No actualizan `mockTables`, inventario ni caja.

Los formularios de productos, inventario y usuarios devuelven modelos mediante
`Navigator.pop`, y sus pantallas consumen el resultado. En contraste, los resultados
de `showAddTableDialog` y `showOpenAccountDialog` son ignorados por `TablesScreen`.

No existe persistencia de negocio en disco ni servidor. Las notificaciones son
objetos ficticios locales; abrir la campana los marca leídos en ese widget. Su
click no abre una operación. No hay WebSocket, polling, cola de trabajos ni sync.

## Integraciones y dependencias externas

| Integración | Estado comprobado |
| --- | --- |
| Backend NestJS | Alcance del usuario y conversación histórica; código y URL de repositorio no disponibles aquí |
| SQL Server | Diseño histórico en ChatGPT; sin conexión, credenciales, DDL o SP en este checkout |
| Endpoints REST | Ninguno identificado en código de aplicación; no hay base URL ni contratos verificables |
| Autenticación/roles efectivos | Sin integración; roles son datos de interfaz |
| Impresión ESC/POS/USB/LAN | Planeada; botón de ticket vacío, sin plugin o canal propio |
| Terminal bancaria/Mercado Pago | Explorada históricamente; sin SDK, cobro o webhook implementado |
| App para meseros | Conceptual; no hay shell/rutas operativas separadas |
| Administración web anterior | Mencionada en ChatGPT; sin repositorio Nuxt/React asociado verificable |
| Multi-tenant | Conceptual; modelos Dart sin empresa/tenant ni aislamiento |

El remoto de este repositorio es `https://github.com/Yahir019cx/Nex_Order_App.git`.
Los ejemplos de endpoints o agentes de los chats no son contratos del sistema.
No se presume acceso a repositorios o bases externas.

## Plataformas y distribución

- Windows: runner C++ y CMake; ventana inicial 1280×720, nombre técnico
  `nex_order_app`. Es la intención operativa reciente del usuario, sin build nuevo
  verificado en este análisis.
- Android: Gradle Kotlin DSL; AGP 8.11.1, Kotlin 2.2.20, wrapper Gradle 8.14,
  Java/JVM 17. SDK de Android delegado a Flutter. ID `com.example.nex_order_app`;
  release configurado con firma debug. El manifiesto principal no declara INTERNET
  (debug/profile sí), a revisar antes de integrar red o fuentes descargables.
- iOS: proyecto Xcode, deployment target 13.0 y bundle `com.example.nexOrderApp`;
  sin prueba de distribución.
- macOS: target 10.15, sandbox habilitado; entitlement release sin permiso de
  cliente de red. Revisar antes de soporte conectado; no es una integración actual.
- Linux: runner GTK/C++, CMake y application ID de ejemplo.
- Web: bootstrap y manifest Flutter con nombre/descripción/iconos de plantilla;
  colores del manifest `#0175C2` todavía distintos de la identidad de la app.

Tener scaffolding para seis destinos no significa que el producto esté validado
en los seis. Login, shell, mesas y usuarios conservan anchos/columnas de escritorio.
Productos e inventario adaptan su grid a 1/2/3 columnas con cortes de 580/900 px.
El panel de mesa fija 460 px y resta ese ancho al selector: hay riesgo de ancho
negativo en áreas pequeñas. No se certificó responsividad móvil.

Las fuentes se usan a través de `google_fonts` sin assets tipográficos declarados;
el funcionamiento en un equipo nuevo sin conexión requiere verificación. No hay
pipeline CI ni suite Dart activa en el árbol versionado. Los tests de Runner en
iOS/macOS son plantillas vacías.

## Evolución de Git

Se revisaron todos los commits alcanzables localmente (9):

| Fecha local del commit | Commit | Cambio visible |
| --- | --- | --- |
| 2026-04-15 | `cf3775d` | Proyecto Flutter inicial y hosts de plataformas |
| 2026-04-15 | `befefc3` | Tema, login, shell, sidebar y topbar |
| 2026-04-15 | `bb11c42` | Módulo de mesas y reorganización admin |
| 2026-04-16 | `b95d67c` | Detalle de mesa, diálogos y selector; widgets de productos |
| 2026-04-16 | `8fe369e` | Modelos de productos/usuarios y CRUD local de productos |
| 2026-04-16 | `640b9ea` | Inventario local |
| 2026-04-16 | `3ea8309` | Usuarios locales |
| 2026-04-16 | `6a09a74` | Historial y resumen de caja con filtros de fecha |
| 2026-09-11 | `d4a7ef4` | Grid adaptable de productos/inventario y eliminación del test widget de plantilla |

`main` y `origin/main` local coincidían; árbol limpio al comenzar. No se hizo fetch,
commit ni push. Los mensajes `feat` no acreditan integración o entrega productiva.
La validación de entorno y los problemas conocidos se concentran en
[ROADMAP.md](ROADMAP.md).
