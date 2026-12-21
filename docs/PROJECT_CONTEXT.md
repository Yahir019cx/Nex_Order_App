# NexOrder Pro — contexto del producto

Fecha de revisión: **2026-12-01**, zona America/Mexico_City.
Código de referencia: `main`, commit `d4a7ef4` (2026-09-11).

## Producto y objetivo

NexOrder Pro es un producto de **SENVIA (Systems + Engineering + Vision)** para
restaurantes, bares y antros. Busca cubrir mesas, cuentas, pedidos/comandas,
catálogo, inventario, usuarios, caja, cobros, cortes e impresión, con una interfaz
moderna y sencilla de operar. El alcance conceptual incluye aplicación para
meseros, administración, reportes, backend NestJS, SQL Server y multi-tenant.

Ese alcance fue proporcionado por el usuario; no equivale a módulos entregados.
Este repositorio contiene una **base de interfaz Flutter con comportamiento local
de demostración**, todavía sin persistencia operativa ni integración de servidor.
No es un POS listo para procesar ventas reales.

La identidad comprobada en código usa tema oscuro y acento `#A38162`, Outfit y
Manrope. Sigue apareciendo NexDevCode en el pie del login y un negocio de ejemplo,
La Santa Bar, en la navegación. Son contenidos actuales del prototipo, no prueba de
tenant ni de un despliegue de cliente. No se modificaron durante este análisis.

## Qué existe y dónde consultar

Hay login visual, shell con navegación, gestión local de productos/inventario/
usuarios, vista de mesas con edición transitoria de consumos y consulta de caja
con cuentas ficticias. Inicio, Corte y Configuración muestran la pantalla
«En desarrollo». La aplicación para meseros no tiene un flujo separado implementado.

| Documento | Responsabilidad |
| --- | --- |
| [AGENTS.md](../AGENTS.md) | Instrucciones para próximas sesiones y convenciones |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Tecnología, navegación, estado, integraciones y Git |
| [DATABASE.md](DATABASE.md) | Modelos Dart verificables y diseño SQL histórico separado |
| [BUSINESS_RULES.md](BUSINESS_RULES.md) | Comportamiento actual y decisiones de negocio históricas |
| [ROADMAP.md](ROADMAP.md) | Estado por módulo, problemas, prioridades y verificación |

El README previo es el de la plantilla Flutter. No había `AGENTS.md` ni `docs/`
con estos contenidos. Se conservó el README y se centralizó aquí el contexto nuevo.

## Recuperación del proyecto Restaurant en ChatGPT

Se localizó el proyecto ChatGPT **Restaurant**
(`g-p-69dc4b0c2dec81918d33399086ec66fc`) mediante el conector de Codex.
Se recorrieron las dos páginas disponibles de conversaciones activas y la página
de archivadas. Se identificaron y consultaron las **10 conversaciones** siguientes
asociadas a Restaurant; no se identificaron otras en la lista de archivadas.

**Límite de recuperación:** las lecturas devolvieron fragmentos recientes de cada
conversación (hasta cinco turnos observados por chat), sin cursor para mensajes
anteriores. Las imágenes no se incluyeron y el canvas mencionado sobre base de
datos no fue entregado. Por tanto, esto es una recuperación y síntesis del contexto
accesible, **no una exportación completa** de mensajes, archivos e instrucciones
del proyecto. No se debe afirmar que se recuperó todo el historial. No se guardaron
transcripciones con datos personales; los enlaces permiten volver a la fuente.

| Conversación original | Contexto recuperado y valor para el proyecto |
| --- | --- |
| [Llevar chat a Desktop](https://chatgpt.com/c/6b0eda97-8848-83e8-877f-d25e1e9a1244) | Preparación de esta continuidad y del alcance general; no prueba implementación |
| [Buscar kit punto de venta](https://chatgpt.com/c/6ac422d2-b944-83e8-adf7-24e269849fb6) | El usuario aclara que será app nativa Flutter Windows; búsqueda de PC i5 con generación y SSD identificables |
| [Impresoras térmicas USB Flutter](https://chatgpt.com/c/6a74f00f-7da0-83e8-a15f-3e2b07a02f5f) | El usuario indica migración a Flutter; se estudian pruebas de impresión USB/Ethernet y ESC/POS |
| [New chat](https://chatgpt.com/c/6a70ebad-f50c-83e8-9862-d8ae78736552) | Pregunta del usuario sobre operar con módem sin internet; no hay respuesta ni resolución en el fragmento |
| [Conexión terminal bancaria](https://chatgpt.com/c/6a346e40-6878-83e8-9406-bcb683e34b61) | Exploración de enviar monto a terminal y Mercado Pago; alternativas del asistente, sin proveedor/SDK acordado |
| [Estrategias para competir en POS](https://chatgpt.com/c/69fe16f7-3334-83e8-98c2-58ad416ac8c9) | Discusión de venta, instalación y soporte directo; propuesta comercial puntual con hardware aparte |
| [Ajuste de mensaje profesional](https://chatgpt.com/c/69e13562-9ee8-83e8-a8ea-5892457f2c40) | Iteraciones anteriores de mensualidad, equipo y referidos; no constituyen política comercial vigente |
| [Backend NestJS Modular Setup](https://chatgpt.com/c/69de8cae-9ac0-83e8-9fb9-7c15c11e0c4f) | Resumen histórico de 15 tablas por schema y decisión explícita de cortes por día; sin scripts locales ni backend comprobado |
| [Recomendaciones hardware POS](https://chatgpt.com/c/69de6847-51d4-83e8-952f-181f3a0f11b7) | Una PC para caja/admin, impresora adicional inalámbrica para barra y consulta de apertura de cajón por botón |
| [Revisión de idea](https://chatgpt.com/c/69dc4b11-dbbc-83e8-bf5a-4d179b88195d) | Diseño anterior del front web y configuración, intención de imprimir desde el inicio, soporte y discusión offline |

### Decisiones y conflictos que conservar

- **Plataforma:** los mensajes más recientes sobre equipo indican Flutter nativo
  Windows; los anteriores hablan de web/Nuxt y agentes locales. Este checkout es
  Flutter. No restaurar la arquitectura web antigua como si fuese la implementación
  actual. El alcance administrativo web sigue siendo conceptual, a precisar cuando
  se trabaje en él.
- **Backend/datos:** el usuario plantea NestJS y SQL Server. El chat histórico
  resume tablas como creadas, pero eso no confirma existencia física, relaciones
  efectivas, versión ni código disponible. Ver [DATABASE.md](DATABASE.md).
- **Cortes:** selección explícita de un día; el usuario pospuso SP y pidió primero
  la tabla. No convertir el SP de ejemplo del asistente en implementación aprobada.
- **Equipo:** caja y administrador comparten PC; se contempló otra impresora para
  barra. No hay modelos de hardware comprados o certificados verificables aquí.
- **Impresión/cajón:** se desea impresión operativa y se exploró apertura del cajón
  por botón separada del ticket. No hay código ni plugin que lo ejecute.
- **Offline:** es una necesidad discutida, no una solución decidida o implementada.
  Las sugerencias de colas/sync/local server siguen siendo alternativas.
- **Comercialización:** hubo distintas cifras y esquemas en los chats. No hay
  precios, mensualidad, garantía o contrato vigentes verificables en este repositorio.
- Las afirmaciones antiguas de asistentes como «POS completo» o «listo para
  producción» describen aspiraciones/diseños; el análisis del código contradice
  considerarlas entregas operativas.

## Alcance de esta revisión

Se inventariaron 169 archivos versionados, 40 archivos Dart en `lib/`, manifiestos,
dependencias, carpetas de seis plataformas y los nueve commits alcanzables por las
referencias locales. Se revisaron modelos, pantallas, callbacks, configuración y
estructura de widgets; no se ejecutaron transacciones, API ni impresión reales.
`build/` y cachés locales se trataron como generados, no como fuente de verdad.

Git estaba limpio al inicio. `main` y la referencia local `origin/main` apuntaban al
mismo commit. No se hizo fetch: esto no garantiza que el servidor remoto no tenga
cambios nuevos. No se accedió a otro repositorio ni a una instancia SQL Server.
No se instalaron paquetes, modificó código fuente, hicieron commits o pushes.

La frase anterior describe las acciones de este encargo. Durante la redacción
aparecieron cambios concurrentes en `analysis_options.yaml`, `pubspec.lock` y la
configuración generada de paquetes. Se conservaron sin sobrescribirlos; el análisis
estático final sobre ese estado pasó. Detalle en [ROADMAP.md](ROADMAP.md).

## Dirección acordada con el usuario — 2026-12-08

Separación solicitada posteriormente: frontend en `nex_order_app`, backend en la
carpeta hermana `NexOrder-WS`, con repositorio propio
[Yahir019cx/NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS).
No volver a colocar código, migraciones o herramientas .NET dentro del frontend.

El usuario confirma backend .NET moderno y SQL Server **desde cero**, sin revisar
ni reutilizar el backend NestJS o DDL antiguos. Se construye por incrementos con
criterio de producto comercial desde el inicio. Ser local o una primera entrega
no justifica reducir seguridad o calidad. Ya existe base .NET de identidad y
aprovisionamiento, pero todavía no API HTTP/login conectado.

Requisitos expresados: administradores dados de alta únicamente mediante SQL
directo, contraseñas con hashing/salt y licenciamiento controlado por el proveedor,
compatible con la intención de operación sin internet. Se mencionan roles admin,
mesero y cajero; el cajero todavía no existe en el enum Flutter. La consulta sobre
`X-SECURE-KEYS` y resistencia a cracking no constituye un mecanismo técnico aprobado.

El alcance inmediato es alta de administradores exclusivamente mediante SQL e
inicio de sesión desde Flutter, con sesiones largas y permisos. El licenciamiento
queda para **el final del proyecto**, sin implementación ni activación en esta etapa.
La elección de tokens se debe justificar por requisitos de producción; JWT no se
descarta por tratarse de una entrega inicial o por operar en red local.

El usuario confirma que **la PC del POS hospedará backend y base de datos**. Caja,
administración y tablets operarán por la red local aunque exista conexión a
internet. La nube se contempla para enviar respaldos, sin dependencia de servicios
externos para operar. Se plantea un posible túnel; la recomendación es reservarlo
para acceso externo opcional y mantener las conexiones internas directas a la LAN.
No se ha elegido proveedor de nube, túnel o mecanismo de descubrimiento del servidor.

Las propuestas de sesiones y aprovisionamiento se registran en
[BUSINESS_RULES.md](BUSINESS_RULES.md). El diseño SQL histórico queda como archivo
de contexto, no como base obligatoria o esquema a migrar.

El usuario autorizó conectar a SQL local y crear la BD con prefijos `XINT_` y
`xsp_XINT_`. Se creó `NexOrderPro`, con cinco tablas de identidad/auditoría/migraciones,
dos SP, roles SQL de ejecución/mantenimiento y herramienta .NET de alta por SQL
directo. No se crearon admins reales o passwords predeterminados. Se probaron 12
casos, incluidos permisos y bloqueos SQL con rollback. Flutter no se modificó;
API HTTP, sesiones/JWT y login siguen pendientes. Detalle de instalación en
[README de NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS/blob/main/README.md).

## Continuidad

### Autenticación implementada — 2026-12-09

Identidad interior aprobada: «SaaS premium que funciona como herramienta operativa».
Paleta explícita Dark/Light, componentes y composición implementados según
[ARCHITECTURE.md](ARCHITECTURE.md). Se mantienen los datos y flujos existentes;
el rediseño visual no amplía la integración operativa con backend. El usuario
realiza la revisión visual en su equipo; no tomar control del escritorio.

Backend y frontend siguen separados. Ya hay API HTTPS en localhost:7243, JWT RS256,
refresh rotatorio y sesiones SQL revocables. Login Flutter valida credenciales y
permiso Admin contra servidor antes de mostrar AppShell; muestra nombre real del
operador, guarda refresh protegido y cierra/revoca sesión. El usuario ya creó su
administrador; no se conoce ni se cambió su contraseña.

Pruebas: 14 casos .NET (incluidos SQL/HTTP con rollback), 10 casos de controlador
Flutter y conexión HTTPS real desde Dart con health=200 y acceso anónimo=401.
Los módulos de mesas/catálogo/inventario/caja conservan datos de demostración.
La validación actual es Windows local; falta instalación del servicio y configuración
de certificados/escucha para tablets LAN. El licenciamiento continúa aplazado.

El usuario pidió cerrar IntegraGO que ocupaba 7243; se cerró ese proceso y se
conservó 7243 para NexOrder. No cambiar puerto automáticamente. El paquete antiguo
Lucide impedía compilar con Flutter instalado: se sustituyó por
`lucide_icons_flutter 4.0.5` conservando los símbolos y la familia visual.

Esta actualización sustituye las menciones anteriores a login/API pendientes.
Contrato y operación del servidor: [README NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS/blob/main/README.md).

Leer primero `AGENTS.md` y estos documentos en siguientes tareas. Mantener cada
hecho con su origen (usuario, código, historial o propuesta), fecha y alcance de
verificación. El backend y el esquema nuevos se diseñarán con los requisitos
vigentes; no dar por vigente el esquema histórico. Los pendientes y límites están
en [ROADMAP.md](ROADMAP.md).
