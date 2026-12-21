# Reglas de negocio y comportamiento observado

Revisión: 2026-12-01. Base: `d4a7ef4`.

**Implementado localmente** significa que existe lógica en Flutter con datos de
demostración. **Planeado/histórico** significa que fue pedido o discutido en
Restaurant o en la sesión actual, sin garantía de implementación. Las propuestas
de este análisis se indican como tales. No se trasladan recomendaciones antiguas
del asistente a reglas aprobadas automáticamente.

## Comportamiento implementado localmente

### Mesas y consumos

Evidencia: `table_model.dart`, `tables_screen.dart`, `tables_filter_bar.dart`,
`open_account_dialog.dart`, `product_selector_panel.dart`, `table_detail_panel.dart`.

- Los estados visibles son Disponible, Ocupada y Cuenta pedida. Se filtran mesas
  por estado y se muestra el conteo de cada grupo. No hay transiciones operativas.
- Una mesa disponible abre un diálogo que acepta un número entero de personas
  mayor que cero. La pantalla ignora el resultado; no ocupa la mesa ni abre cuenta.
- Agregar mesa devuelve nombre y número del diálogo, pero su resultado tampoco
  se incorpora al grid. No es un alta implementada.
- Al seleccionar una mesa ocupada o con cuenta pedida se copia su lista inicial
  de consumos al panel. Seleccionar de nuevo la misma mesa cierra el detalle.
- Agregar producto aumenta cantidad si coincide su **nombre**; conserva el precio
  del renglón existente. Si no existe, crea un renglón con el precio del producto.
  Esta es la lógica actual, no una política aprobada de identificación/precios.
- El selector permite cantidades positivas mediante sus controles. No valida
  existencia, stock o disponibilidad de producto y no filtra `isActive`.
- El panel permite seleccionar cantidad a eliminar desde 1 hasta la cantidad de
  la línea; al quedar en cero se elimina el renglón. No hay motivo, autorización
  remota, auditoría ni devolución de inventario.
- La eliminación se condiciona visualmente a `isAdmin`, cuyo default es `true`;
  la pantalla no lo liga a una sesión. No es control de permisos efectivo.
- Importe de línea = cantidad × precio unitario. Subtotal = suma de líneas;
  Total = Subtotal. No hay impuestos, descuento, propina o servicio calculado.
- Editar consumos solo afecta la selección temporal. Cerrar/reabrir o cambiar de
  mesa restaura los consumos del mock. No se generan ventas ni cuentas de caja.
- «Imprimir ticket» tiene callback vacío; no envía trabajos ni produce comprobantes.

### Productos y categorías

Evidencia: `product_model.dart`, `products_screen.dart`, `product_form_dialog.dart`.

- Alta/edición exige nombre no vacío, precio parseable y categoría seleccionada.
  La descripción es opcional. No hay validación explícita de precio positivo,
  máximo, dos decimales o unicidad del nombre en la función de guardado.
- Las altas usan ID local por milisegundos. Edición conserva ID y actividad.
- Se puede pausar/reactivar o eliminar, con confirmaciones en la tarjeta.
- Búsqueda por nombre sin distinguir mayúsculas y filtro por categoría exacta.
- Se pueden añadir nombres de categoría no vacíos en la pantalla, evitando
  duplicados textuales exactos. No hay entidad persistente, renombre o borrado.
- El formulario sigue ofreciendo `productSections` fijo y no las categorías
  añadidas a `_sections`: crear una categoría no habilita asignarla en el formulario.
- Las modificaciones no llegan al selector de productos de mesas.

### Inventario

Evidencia: `inventory_model.dart`, `inventory_screen.dart`, `inventory_form_dialog.dart`.

- Alta/edición exige nombre, cantidad entera, unidad y categoría. El umbral se
  interpreta como entero o toma 5 por defecto. Los campos numéricos de UI usan
  solo dígitos; las reglas no están centralizadas en un dominio o servidor.
- Stock bajo cuando `quantity <= lowStockThreshold` (incluye igualdad).
- Ajustes rápidos de +1 y −1; no se resta si la cantidad ya es cero.
- El stock se maneja en enteros con unidad como texto libre. No hay decimales de
  insumos, movimientos históricos, recetas, compras o descuento por venta.
- Se busca por nombre y filtra por categoría. Se puede eliminar con confirmación.
- Las nuevas categorías presentan la misma desconexión con el formulario que
  Productos: este usa `inventorySections` fijo.
- Inventario y catálogo de venta son listas independientes sin relación por ID.

### Usuarios y acceso

Evidencia: `user_model.dart`, `users_screen.dart`, `user_form_dialog.dart`, login.

- Roles disponibles: Admin y Mesero. Se agrupan tarjetas por rol.
- Crear requiere nombre, rol y texto de contraseña no vacío. Al editar no exige
  contraseña. El generador usa `Random.secure()` para 12 caracteres.
- La contraseña no forma parte del modelo devuelto, no se guarda ni se envía;
  crear/editar un usuario no establece credenciales válidas.
- Se puede pausar/reactivar y eliminar usuarios con confirmación. No se protege
  al último administrador ni al usuario actual; no existe sesión real.
- El login acepta la navegación sin validar entradas. No hay autorización por
  roles, autenticación, recuperación de acceso ni pertenencia a empresa.

### Caja

Evidencia: `cashier_model.dart`, `cashier_screen.dart`, widgets de caja.

- Consulta cuentas ficticias cerradas del día elegido; por defecto usa hoy.
- La búsqueda opera sobre nombre de mesa sin distinguir mayúsculas. Una mesa
  puede aparecer varias veces en el historial porque hay varias cuentas mock.
- Orden descendente de `closedAt`.
- El resumen suma total, efectivo, tarjeta y cantidad de cuentas **del conjunto
  filtrado**. Buscar una mesa también cambia las cifras bajo «Ventas del día».
- La comparación de fecha usa año/mes/día del `DateTime`, sin zona ni jornada
  comercial configurables. El calendario permite elegir un solo día.
- Los importes de caja se muestran con dos decimales; no se valida que efectivo
  más tarjeta sea igual al total al construir `ClosedAccount`.
- No cobra, cierra cuentas operativas, procesa tarjetas, da cambio, registra
  movimientos, genera cortes ni muestra/reimprime el ticket detallado.

### Interfaz y notificaciones

Sidebar expandible/colapsable. Topbar con notificaciones ficticias que se marcan
leídas al abrirse; sin conexión con stock o mesas. Inicio, Corte y Configuración
usan el placeholder de desarrollo. No hay envío a cocina/barra ni reportes reales.

## Requisitos y acuerdos históricos recuperados

Las fuentes y límites de lectura se registran en
[PROJECT_CONTEXT.md](PROJECT_CONTEXT.md#recuperación-del-proyecto-restaurant-en-chatgpt).

| Tema | Intención o acuerdo | Estado |
| --- | --- | --- |
| Caja/admin | Usar la misma PC; mensajes posteriores aclaran Flutter nativo Windows | Intención explícita del usuario; sin operación productiva verificada |
| Impresoras | Impresora de caja y otra inalámbrica en barra; se desea incluir impresión desde el inicio | Planeado; hardware definitivo e integración pendientes |
| Cajón | Usuario consulta abrirlo con botón separado de imprimir | Intención histórica; permisos y auditoría sugeridos por asistente, no implementados |
| Cortes | Usuario selecciona **un día**, se contabilizan ventas de esa fecha y se genera corte | Acuerdo explícito; pantalla y generación pendientes |
| Persistencia de corte | Snapshot por empresa/día, unicidad de ese par en DDL histórico | Diseño del chat, no tabla verificada |
| SP de corte | Usuario pide por ahora tabla y no enfocarse en SP | No existe SP confirmado; ejemplo de asistente no es contrato |
| Empresa/tenant | Alcance multi-tenant; empresa como raíz en diseño SQL histórico | Pendiente de implementación y validación |
| Meseros/comandas | App de meseros, captura y envío de pedidos | Alcance del producto; sin módulo operativo separado |
| Configuración/soporte | Se discutieron negocio, ticket, pagos, impresoras, seguridad, preferencias y contacto de soporte | Diseño histórico; placeholder actual |
| Offline | Operación ante falla de internet y consulta sobre módem sin internet | Necesidad discutida; sin diseño aprobado comprobable |
| Terminal | Explorar envío de monto e integración Mercado Pago/bancaria | Sin proveedor/modelo/SDK decidido ni contrato API |

Los precios, mensualidades y referidos históricos variaron. No son reglas vigentes
de este sistema; no implementar facturación comercial a partir de ellos.

## Autenticación y licencias — requisitos del usuario, 2026-12-08

- Backend .NET y esquema nuevos desde cero; no revisar ni reutilizar NestJS/DDL
  anteriores. Incrementos pequeños con criterios de producción/comercialización.
- Primera etapa: aprovisionamiento SQL de administradores e inicio de sesión
  desde Flutter. No justificar decisiones de seguridad por ser una API inicial/local.
- Contemplar sesiones de trabajo largas y roles admin, mesero y posiblemente cajero.
- Solo dar de alta administradores mediante SQL directo; sin registro público ni
  alta/promoción de administradores desde la interfaz o API de negocio.
- Usar hashing de contraseñas con salt, sin contraseñas almacenadas en claro.
- El proveedor debe poder habilitar licencias de uso y elevar la resistencia a
  manipulación, teniendo presente el objetivo offline. Este requisito se aplaza al
  **final del proyecto**; no implementar licenciamiento durante autenticación.

### Orientación técnica y estado de implementación

Actualización 2026-12-08: hasher, normalización, SQL de aprovisionamiento, roles de
base y auditoría de intentos **ya implementados**, descritos en
[DATABASE.md](DATABASE.md) y [README de NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS/blob/main/README.md). Sin admins
reales creados. Se aplica bloqueo de 5 minutos después de 5 fallos, con actualización
transaccional. Sesiones/tokens, API, control de acceso HTTP y Flutter siguen pendientes.
Los demás puntos de esta sección conservan carácter de propuesta.

- Utilizar `PasswordHasher` de ASP.NET Core Identity o componentes establecidos,
  sin implementar criptografía propia ni reemplazar el hasher con `HASHBYTES` SQL.
  Generar el hash con una utilidad de aprovisionamiento y ejecutar SQL parametrizado
  bajo una identidad de mantenimiento sobre el esquema nuevo de identidad.
- Aplicar la restricción de administrador también en permisos SQL: la identidad
  de ejecución no debe poder crear/promover admins mediante una operación genérica.
  Quien controle SQL como DBA queda fuera de esa barrera de permisos.
- Sesiones revocables en servidor local, vencimiento absoluto por jornada,
  bloqueo por inactividad y reautenticación para acciones sensibles. Duraciones,
  concurrencia y recuperación tras reinicio siguen pendientes de acordar.
- JWT y tokens opacos son alternativas de producción, no niveles de calidad.
  Se propone evaluar access JWT de corta duración, refresh token rotatorio con hash
  en servidor y sesión revocable. No está implementado ni aprobado el contrato.
  Si se exige revocación inmediata, comprobar sesión/estado también al autorizar
  peticiones; revocar solo el refresh no invalida un JWT ya emitido por sí mismo.
- No tratar una clave compartida embebida en Flutter o un header `X-SECURE-KEY`
  como secreto confiable o sustituto de identidad, permisos y TLS.
- Propuesta histórica de licencia, diferida al final: privada fuera del negocio, pública en servidor
  local; evaluar empresa, instalación, capacidades y plazo offline. No usar un flag
  editable de SQL como única prueba de licencia.
- La revocación inmediata exige comunicación; offline solo se puede aplicar el
  último estado verificable y su vigencia. Gracia, caducidad, reloj atrasado y
  recuperación/reinstalación deben tener política explícita. No prometer protección
  absoluta frente a quien controla máquina, binarios y base de datos.

Fuentes de orientación: [PasswordHasher](https://learn.microsoft.com/en-us/aspnet/core/security/data-protection/consumer-apis/password-hashing?view=aspnetcore-10.0),
[sesiones OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html),
[secretos de clientes nativos, RFC 8252](https://www.rfc-editor.org/rfc/rfc8252),
[firmas digitales .NET](https://learn.microsoft.com/en-us/dotnet/standard/security/cryptographic-signatures).

## Reglas aún por definir antes de operar (propuesta de análisis)

### Autenticación vigente — 2026-12-09

Login y sesión ya están implementados. No hay endpoint de registro/promoción de
admins. La API valida hash, cuenta activa y bloqueo; limita intentos HTTP y aplica
5 fallos → 5 minutos de bloqueo en SQL. Respuesta inválida uniforme, sin distinguir
usuario inexistente/bloqueado/inactivo. El frontend exige Admin tanto en respuesta
como en autorización de servidor. Mesero/Cajero quedan preparados en roles, sin flujo UI.

JWT de máximo 10 minutos; sesión absoluta 16 horas e inactividad SQL 30 minutos.
Refresh no cuenta como actividad ni amplía el plazo absoluto. Flutter cierra por
10 minutos sin interacción, detecta revocación al verificar y revalida al reanudar.
Estas duraciones se implementaron como política explícita, a ajustar por requisitos
operativos, sin afirmar que fueran acordadas individualmente antes.

Cada refresh es de un solo uso: reutilización revoca la familia. Si se pierde la
respuesta de renovación, se requiere login en vez de reintentar silenciosamente
el token antiguo. Logout offline borra admisión local y encola revocación protegida;
sin comunicación no se promete revocación inmediata en servidor. Password actualizado
por SQL cambia versión de seguridad e invalida las sesiones anteriores.

Los apartados previos que indican login mock son descripción histórica de la
revisión inicial. Las reglas operativas restantes siguen pendientes.

### Decisiones operativas pendientes

1. Ciclo de cuenta: apertura, responsable, cambios de mesa, división/unión,
   solicitud de cuenta, pago, cancelación, reapertura y cierre. Qué acciones puede
   hacer cada rol y qué requiere autorización.
2. Dinero: moneda, precisión, precios con/sin impuestos, propinas, descuentos,
   servicio, redondeo, pagos mixtos, cambio, devoluciones y conciliación.
3. Identidad: relación producto/consumo y snapshot de precio, cambios de catálogo
   durante una cuenta abierta y tratamiento de productos pausados.
4. Inventario: vínculo con venta, consumo fraccionario, recetas, mermas y auditoría
   de ajustes. No asumir que la suma/resta de la UI define este comportamiento.
5. Cortes: fecha de apertura o cierre para ventas nocturnas, zona horaria y jornada
   por negocio, ventas posteriores al corte, permisos e inmutabilidad. El SP de
   ejemplo usa `createdAt`, mientras caja filtra `closedAt`: resolver la diferencia.
6. Concurrencia/recuperación: dos meseros en la misma cuenta, reintentos de pago,
   desconexión, pedidos duplicados y reimpresión tras fallos.
7. Impresión: destinos por área, copia/reimpresión, confirmación de salida,
   tratamiento de error y apertura de cajón. Validar hardware real.

Son decisiones pendientes, no funciones implementadas ni una ampliación aprobada
del alcance. Prioridades de continuación: [ROADMAP.md](ROADMAP.md).
