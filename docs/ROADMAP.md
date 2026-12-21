# Estado, pendientes y continuación

Revisión: 2026-12-01; base `d4a7ef4`. No se asignan fechas ni porcentajes de avance
sin una estimación y un alcance acordados.

## Rediseño del interior — 2026-12-09

Implementado sistema visual Dark/Light con la paleta exacta indicada por el usuario;
tokens/componentes y arquitectura en [ARCHITECTURE.md](ARCHITECTURE.md). Sidebar
oficial con grupos, colapsado y selección tenue; header compacto y selector de tema
compartido. Composición revisada de mesas, catálogo, inventario, usuarios, caja,
formularios y estados vacíos, conservando modelos, callbacks y navegación.

El usuario reportó filas desalineadas en el sidebar. Se corrigió el centrado del
contenido en toda la altura de 44 px, tamaño uniforme de iconos y centrado del modo
contraído. La prueba verifica centros de icono/texto para las ocho opciones, ambos
temas y diferentes tamaños; no solo ausencia de overflow.

Validación final de esta entrega:
- `flutter analyze --no-pub`: sin incidencias.
- `flutter test`: **14 pruebas correctas** (10 autenticación, 2 login, 2 interior).
  Las del interior recorren las ocho opciones en 1280×800, 1024×768, 1920×1080 y
  800×600, Dark/Light; prueban filtros, detalle/selector, formularios, cantidades,
  sidebar y cambio de tema. Se corrigió el grid fijo del selector que desbordaba.
- `flutter build bundle --debug --no-pub`: correcto; no se sustituyó ni se cerró
  el ejecutable Windows que tenía abierto el usuario.
- Capturas de renderizado con NEXORDER_VISUAL_CAPTURE=1 en
  `build/interior-review` (incluyen overlays de formularios). La revisión nativa
  interactiva queda a cargo del usuario por instrucción expresa: no usar control
  del escritorio, ni abrir/cerrar/manejar sus ventanas.

Sin dependencias nuevas ni cambios en backend. Inicio, corte y configuración
continúan como secciones en desarrollo; no se inventaron gráficas, reportes,
permisos, paginación, impresión ni persistencia. Datos de operación/notificaciones
siguen siendo los mocks existentes. Este trabajo no completa el ciclo del POS.

## Entrega visual y reparación de arranque — 2026-12-09

- Implementado login a pantalla completa basado en REF_VISUAL, marca oficial,
  escena operativa, curva dorada, formulario nativo y firma POWERED BY SENVIA.
  El usuario confirmó la fidelidad del resultado; pidió selector de tema visible,
  que se agregó arriba a la derecha. Dark/Light comparten composición.
- Fuentes locales con OFL, icono Windows oficial y título/ejecutable NexOrder Pro /
  NexOrderPro.exe. No se cambiaron autenticación, navegación ni backend funcional.
- `flutter analyze --no-pub`: sin incidencias; `flutter test`: 12 pruebas correctas
  (10 del controlador y 2 del login). Login probado en 1724×912, 1280×720,
  1920×1080, 2560×1080, 1024×768 y 800×600, en ambos temas. Capturas opcionales:
  NEXORDER_VISUAL_CAPTURE=1, salida ignorada `build/login-review`.
- `flutter build windows --debug` generó NexOrderPro.exe; se abrió la app nativa
  para revisión. Las ventanas antiguas pueden conservar el icono/título anterior
  hasta cerrarlas. No se instalaron dependencias nuevas para el rediseño.
- Visual Studio no arrancaba la API por clave SelfHostWebServer duplicada.
  Se cerró VS y se conservaron sus cachés de solución y evaluación en `.vs` del
  backend con sufijo `.before-f5-20261209134837`. Se reabrió NexOrder.slnx y el
  usuario confirmó que **F5 ya funciona**. No se cambió el código de la API.
  La instancia externa de diagnóstico se cerró; arranque habitual a cargo del
  usuario desde VS, conservando 7243. No levantar la API por fuera para sustituir F5.

## Prioridad actualizada — 2026-12-08

El usuario confirma backend .NET moderno **nuevo desde cero**, sin revisar ni
reutilizar NestJS/DDL anteriores. Las entregas son incrementales con calidad de
producción desde el inicio; no reducir seguridad por ser una API local o inicial.
La prioridad es **alta SQL de administradores e inicio de sesión desde Flutter**.
Hay base .NET de identidad y aprovisionamiento, pero aún no API HTTP; las matrices
históricas describen el frontend de demo.

Despliegue confirmado: backend y SQL Server en la PC del POS; operación por LAN sin
dependencia de internet. Nube contemplada para respaldos y túnel opcional para acceso
externo. Los dispositivos dentro del restaurante no deben depender del túnel.

Primera entrega propuesta: diseñar esquema nuevo de identidad → preparar base .NET
→ aprovisionar admin exclusivamente por SQL con hash generado por herramienta
confiable → login/sesión revocable/permisos → conectar Flutter → probar rechazo,
expiración, revocación y funcionamiento sin internet. No incluir CRUD completo del
administrador, ventas o pagos en esta entrega.

Licenciamiento aplazado explícitamente hasta el final del proyecto. No añadir
activación, emisión o validación de licencias al alcance inmediato. Las propuestas
anteriores de implementarlo después del login quedan sustituidas por este acuerdo.
Diseño de tokens/sesiones pendiente de concretar con requisitos de producción;
orientación y requisitos en [BUSINESS_RULES.md](BUSINESS_RULES.md).

## Entrega ejecutada — 2026-12-08: identidad SQL y aprovisionamiento

El backend se separó después a `../NexOrder-WS` y al repositorio independiente
[NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS), por petición expresa.
Esta carpeta conserva solo frontend y documentación; las instrucciones de backend
se mantienen en su propio README/AGENTS, sin duplicar código.

- BD `NexOrderPro` creada en SQLEXPRESS local con Windows Authentication.
- Cinco tablas, dos SP y roles SQL separados; nomenclatura `XINT_`/`xsp_XINT_`.
- Alta de Admin por herramienta .NET de mantenimiento con SQL parametrizado y
  contraseña capturada oculta. PasswordHasher Identity V3 y salt integrado.
- Sin admins por defecto; sin logins SQL ni cuenta de servicio creados.
- Compilación Release sin errores/advertencias; 12 pruebas exitosas, dos con SQL
  real y rollback. Migraciones repetidas sin duplicar objetos; cero datos de prueba.
- Pendiente inmediato: API HTTPS/OpenAPI, autenticación real, sesiones/refresh,
  rate limiting, permisos y conexión Flutter. No se implementó licenciamiento.
- Falta configurar identidad Windows del servicio con `XINT_AppRuntime`, certificado
  confiable y despliegue. El usuario de desarrollo sysadmin no es cuenta productiva.
- No se modificó Flutter ni los cambios ajenos de analyzer/lockfile. Sin commits/pushes.

Ver [README de NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS/blob/main/README.md) para comandos y límites concretos.

## Estado del frontend por funcionalidad

### Entrega de autenticación — 2026-12-09

- API HTTPS/JWT RS256 y sesiones/refresh en SQL implementados en NexOrder-WS.
- Login Flutter real, restauración protegida, Admin validado por servidor,
  renovación serializada, errores visibles, logout/revocación y ruta protegida.
- Roles SQL Admin/Cajero/Mesero; frontend de este incremento solo Admin.
- 14 pruebas .NET y 10 Dart de auth exitosas; TLS real desde Dart verificado.
- Flutter analyze sin incidencias. Lucide antiguo incompatible con IconData final
  se reemplazó por lucide_icons_flutter, sin cambiar la familia de iconos.
- Se archivó la caché generada Windows que apuntaba al perfil antiguo de otra PC;
  no se borró fuente ni datos SQL para recompilar.
- Sin nuevas credenciales predeterminadas, sin leer/cambiar password del admin real.
- Pendientes de distribución: servicio Windows/cuenta dedicada, certificado LAN,
  tablets, respaldos/recuperación, assets de fuentes offline y carga en hardware real.

La matriz siguiente conserva la base de módulos; login/API/sesiones ya no son
pendientes de implementación, aunque siguen pendientes las validaciones de despliegue.

**La entrega verificable es un prototipo administrativo Flutter.** Hay componentes
visuales y lógica local útiles como base, pero ninguna venta completa con
autenticación, persistencia, cobro e impresión ha sido verificada.

| Módulo | Implementado en código | Incompleto o pendiente |
| --- | --- | --- |
| Tema y shell | Material 3 oscuro, acento, tipografías, sidebar colapsable y topbar | Adaptación integral a móvil, identidad de distribución y sesión |
| Login | Autenticación HTTPS, tokens/sesión, errores, restauración y rutas protegidas | Instalación del servicio y validación LAN/tablets |
| Inicio | Placeholder | Dashboard y métricas reales |
| Mesas | Grid, estados mock, filtros y detalle de consumos | Altas efectivas, abrir cuenta, transiciones, asignación, cierre y persistencia |
| Consumos | Agregar/retirar cantidades en panel temporal, calcular total | ID de producto/venta, guardado, comandas, cocina/barra, concurrencia |
| Productos | CRUD local, pausa, búsqueda, filtro, alta visual de categorías | Persistencia, categorías conectadas al formulario y catálogo compartido con mesas |
| Inventario | CRUD local, +/−, umbral y alerta | Persistencia, movimientos/auditoría y vínculo con ventas |
| Usuarios | CRUD local, roles, actividad y generador de contraseña | Credenciales, autorización, tenant y protección de operaciones |
| Caja | Historial mock, día, búsqueda y resumen efectivo/tarjeta | Cobro real, detalle/reimpresión, cierre de cuentas y movimientos |
| Corte | Menú y título | Pantalla y generación por día/empresa; persistencia y reglas nocturnas |
| Configuración | Menú y título | Negocio, tickets, pagos, impresoras, seguridad y soporte |
| Impresión/cajón | Botón visual de ticket | Driver/plugin, generación de documento, envío, errores y cajón |
| Meseros | Rol enum | Aplicación/flujo operativo diferenciado y permisos |
| Reportes | Sumas sobre mocks de caja | Información administrativa persistente y exportación |
| .NET/API | Base de identidad, hasher y utilidad SQL en el repositorio separado NexOrder-WS | API HTTP, sesiones y conexión Flutter |
| SQL Server | `NexOrderPro` creada con identidad, auditoría, SP y permisos | Sesiones, operación, respaldos y despliegue |
| Multi-tenant | Alcance conceptual | Empresa/sesión, aislamiento, integridad y pruebas |
| Offline/LAN | Discusión histórica | Decisión de despliegue, almacenamiento y recuperación |
| Terminal bancaria | Exploración histórica | Proveedor y contrato; integración de cobro, si se confirma alcance |

## Problemas técnicos detectados

Los siguientes hallazgos proceden de lectura estática, salvo la ejecución del
analizador indicada en la sección de comprobaciones. No se repararon durante este
encargo. La prioridad indica orden sugerido antes de operación real.

| Prioridad | Problema y efecto | Evidencia |
| --- | --- | --- |
| Resuelto durante revisión por cambios concurrentes | La resolución inicial apuntaba a caché no disponible; el análisis inicial falló y el final pasó | `.dart_tool/package_config.json`, dos ejecuciones de `flutter analyze --no-pub`; ver comprobaciones |
| Crítica antes de producción | Login entra sin comprobar credenciales; todas las pantallas carecen de autorización real | `features/Auth/widgets/login_form_panel.dart`, `main.dart`, `app_shell.dart` |
| Crítica antes de producción | No hay persistencia: altas/ediciones se pierden al cambiar de módulo o reiniciar | Listas en cada `screens/*`, reemplazo de widget en `AppShell` |
| Alta | Abrir cuenta y crear mesa no consumen el resultado del diálogo | `tables_screen.dart`, `open_account_dialog.dart`, `add_table_dialog.dart` |
| Alta | Cambios de consumos se descartan al reseleccionar mesa; no llegan a caja ni inventario | `_orderItems` y `_handleTableTap` en `tables_screen.dart` |
| Alta | Productos en mesas proceden del mock original: cambios y pausa del catálogo no se aplican al selector | `products_screen.dart` vs `product_selector_panel.dart` |
| Alta | Crear categorías modifica tabs locales, pero los formularios siguen usando listas constantes | `_sections`, `productSections`, `inventorySections` en pantallas/formularios |
| Alta | Edición de precio inicializa el campo con `toStringAsFixed(0)`: guardar sin cambiar puede perder centavos | `product_form_dialog.dart`, inicialización de `_price` |
| Alta | Importes de consumo se muestran sin decimales aunque el modelo acepta `double`; falta política monetaria | `table_detail_panel.dart`, `product_selector_panel.dart`, `OrderItem` |
| Alta | Identificación de líneas por nombre puede fusionar productos distintos con igual nombre; precio anterior se conserva | `_addProduct`/`_removeItem` en `tables_screen.dart` |
| Alta | Contraseña del formulario se descarta; flags de rol/actividad no controlan operaciones | `user_form_dialog.dart`, `user_model.dart`, `TableDetailPanel.isAdmin` |
| Alta | Ticket no imprime; faltan pago/cierre/comanda y cualquier operación con terminal | `table_detail_panel.dart`, ausencia de servicios e integraciones |
| Media | Panel fijo 460 px y selector calculado por resta; layouts de login, mesas, usuarios y barras con anchos/columnas fijos | `tables_screen.dart`, `login_screen.dart`, `tables_grid.dart`, `users_screen.dart` |
| Media | Filtros de caja alteran también «Ventas del día»; puede confundirse subtotal de búsqueda con total diario | `_filtered` y `CashierSummaryCard` en `cashier_screen.dart` |
| Media | Fechas relativas del mock y filtro por calendario local no modelan jornada nocturna ni zona del tenant | `cashier_model.dart`, `cashier_date_utils.dart` |
| Media | No hay suite Dart activa/CI; test widget inicial fue eliminado en último commit | Git `d4a7ef4`, ausencia de `test/`, `integration_test/`, `.github/workflows/` |
| Media | Dependencia de fuentes externas sin assets declarados: operación sin conexión aún por comprobar | `app_text_styles.dart`, `pubspec.yaml` |
| Media | Formularios asincrónicos llaman `setState` tras `await` sin comprobar `mounted`; posible fallo si pantalla se desmonta | `_openForm` en productos, inventario y usuarios |
| Media | Controladores temporales de «Nueva categoría» no se liberan explícitamente | `_addSection` en productos e inventario |
| Distribución | Identificadores/nombres/iconos de plantilla, web con color distinto; Android release usa firma debug | Manifiestos, runners y `android/app/build.gradle.kts` |
| Distribución | Android principal sin INTERNET y macOS release sin entitlement de cliente de red | Manifiesto Android y `macos/Runner/Release.entitlements`; revisar al añadir red |

El estado de prototipo explica varios huecos, pero no los convierte en funciones
terminadas. No se encontraron endpoints ni consultas SQL que permitan evaluar
seguridad o rendimiento del backend. Este análisis no es una auditoría exhaustiva
de seguridad ni acredita preparación para producción.

## Continuación recomendada

### 1. Recuperar una base verificable de desarrollo

- Conservar una resolución válida de las dependencias declaradas y revisar el diff
  concurrente del lockfile. Si vuelve a fallar la caché, usar `flutter pub get`;
  no ejecutar upgrades globales. El análisis final ya pasó en el entorno actual.
- Mantener `flutter analyze` como comprobación al cambiar código; separar lints
  reales de errores de caché.
- Ejecutar la app en Windows y verificar navegación, formularios, cantidades,
  centavos y tamaño de ventana. Registrar resultados reales.
- Corregir primero la pérdida de centavos, categorías desconectadas y resultados
  de diálogos ignorados cuando el usuario autorice desarrollo.

### 2. Alinear datos e integración sin rehacer la UI

- Crear backend .NET y esquema SQL nuevos conforme al acuerdo del 2026-12-08.
  No revisar o migrar NestJS ni adoptar automáticamente el diseño SQL histórico.
- Definir contratos, IDs, dinero, fechas y errores a partir de requisitos actuales
  y registrar el esquema implementado en [DATABASE.md](DATABASE.md).
- Conectar autenticación, empresa y permisos de servidor antes de usar datos reales.
- Compartir el catálogo y el estado operativo entre módulos con la solución más
  pequeña que permita el flujo. Elegir mecanismo de estado por necesidad medida.

### 3. Completar una operación vertical de POS

Orden propuesto: abrir mesa/cuenta → agregar productos → guardar/enviar comanda →
cobrar → cerrar → consultar en caja → imprimir/reimprimir.

- Persistir cada paso, separar snapshot del consumo del catálogo editable y
  validar totales/autorización en servidor.
- Asegurar que dos dispositivos y los reintentos no dupliquen consumos o pagos.
- Integrar primero una impresora real del destino acordado (Windows), con errores
  visibles y reimpresión controlada. Validar USB o red sobre hardware identificado.
- No asumir que registrar pago con tarjeta equivale a una transacción bancaria.
- Probar de forma útil pérdida de conexión, fallo de impresión y cierre repetido.

### 4. Cortes, configuración y administración

- Implementar cortes de un día por empresa tras acordar fecha/jornada y verificar
  DDL, permisos y unicidad. El resumen de Caja no sustituye un corte persistido.
- Conectar usuarios, inventario y categorías; establecer reglas mínimas de cambios
  y auditoría necesarias para operación real.
- Implementar configuración de negocio/ticket/impresoras y soporte, conservando
  identidad visual. Después, reportes basados en ventas reales.

### 5. Resiliencia, meseros y distribución

- Implementar el despliegue local/LAN confirmado: backend y base en PC del POS;
  verificar operación sin internet, reinicio y recuperación de servicio.
- Definir respaldo local y copia cifrada externa, retención y restauración probada.
  Túnel externo opcional fuera del flujo operativo interno; proveedor por definir.
- Validar flujo de meseros y sus permisos en tamaños/dispositivos objetivo.
- Medir rendimiento con volumen real; introducir paginación/caché solo donde se
  requiera. Revisar blurs y grids en equipos de destino antes de optimizar por intuición.
- Preparar identidad de aplicación, firma e instalador, respaldos, recuperación y
  actualización. Ninguno de esos pasos se ejecutó como parte de este análisis.

Estas etapas son propuestas de orden de trabajo, no autorización para cambiar el
código ni compromisos de entrega. Terminal bancaria, sync offline avanzado,
exportaciones y reportes ampliados requieren alcance concreto antes de desarrollarse.

## Comprobación del repositorio y Git

- Inventario: 169 archivos versionados y 40 archivos Dart en `lib/` al inicio.
- Se revisaron estructura, dependencias, modelos, pantallas, widgets de operación,
  manifiestos y nueve commits locales; historia en [ARCHITECTURE.md](ARCHITECTURE.md).
- Árbol inicial limpio; `main` y referencia local `origin/main` en `d4a7ef4`.
  No se hizo fetch ni se verificó el estado remoto en vivo.
- No se encontraron scripts SQL, proyecto NestJS ni contratos API en el checkout.
- La entrega de esta sesión consiste únicamente en los seis Markdown solicitados.

## Comprobación estática de Flutter

Comando ejecutado: `flutter analyze --no-pub`.

Resultado: **código de salida 1, 132 incidencias**. Entre ellas:
`include_file_not_found` para `flutter_lints/flutter.yaml`, `uri_does_not_exist`
para `google_fonts` y `lucide_icons`, y errores derivados de símbolos no resueltos.
El comando reportó 50.5 s de análisis.

Se inspeccionó `.dart_tool/package_config.json`: los paquetes anteriores apuntan a
una caché absoluta bajo un perfil Windows distinto del usuario actual. Es evidencia
de configuración local obsoleta/no portable; no demuestra incompatibilidad de las
dependencias declaradas. **No son 132 defectos independientes confirmados del código.**

Este encargo no ejecutó `pub get`, instaló paquetes ni reparó el archivo generado.
Durante la redacción aparecieron cambios concurrentes en `analysis_options.yaml`,
`pubspec.lock` y `.dart_tool/package_config.json`; se conservaron sin revertirlos.
El analizador incorpora exclusiones de `build/` y hosts de plataforma; el lockfile
cambia cuatro dependencias transitivas (`matcher`, `meta`, `test_api`, `vector_math`).
Se comprobó que las rutas actuales de los tres paquetes antes fallidos ya existen.

Se repitió **`flutter analyze --no-pub` sobre el estado actual**: **salida 0,
«No issues found!», 1.2 s**. Este es el resultado final de análisis estático y
sustituye al bloqueo inicial. No atribuir esa reparación o las modificaciones
concurrentes a esta entrega documental. El árbol final incluye esos dos archivos
versionados modificados, además de los seis Markdown nuevos de este encargo.

La compilación y las pruebas de ejecución quedan sin verificar. No se añadieron
tests para este cambio exclusivamente documental. Las plantillas Runner de
iOS/macOS contienen tests vacíos, sin cobertura funcional del producto.

## Comprobación del contexto histórico de ChatGPT

Se localizaron y leyeron los fragmentos disponibles de 10 conversaciones asociadas
a Restaurant, además de recorrer la lista de archivadas. Fuentes, acuerdos y
límites en [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md). No se recuperaron todas las
imágenes, canvas ni mensajes antiguos. Los fragmentos de diseño SQL y ejemplos de
asistentes no se ejecutaron ni se adoptaron como especificación vigente.

## Archivos de memoria persistente de esta entrega

- `AGENTS.md`: entrada obligatoria para próximas sesiones y reglas de trabajo.
- `docs/PROJECT_CONTEXT.md`: producto, procedencia, contexto Restaurant y límites.
- `docs/ARCHITECTURE.md`: arquitectura actual, plataformas, integración e historia.
- `docs/DATABASE.md`: modelos reales y esquema histórico claramente separado.
- `docs/BUSINESS_RULES.md`: comportamiento local, acuerdos y reglas por definir.
- `docs/ROADMAP.md`: estado, problemas y siguiente secuencia de trabajo.

Actualizar estos documentos cuando cambie su evidencia; no duplicar transcripciones
ni crear otra fuente de verdad paralela.
