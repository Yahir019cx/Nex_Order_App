# Datos, modelos y relaciones

Revisión: 2026-12-01. Código base: `d4a7ef4`.

**Acuerdo posterior, 2026-12-08:** backend .NET y esquema SQL nuevos desde cero.
No revisar/migrar NestJS ni DDL previos como requisito para comenzar. Las tablas
históricas de este documento se conservan como contexto, sin carácter normativo.
La primera etapa diseñará identidad, admins aprovisionados por SQL y sesiones;
ya tiene tablas de identidad implementadas, descritas abajo. Este acuerdo sustituye las propuestas
de recuperación del backend/DDL de la revisión inicial que aparecen más abajo.

## Backend separado — 2026-12-08

El backend y los scripts SQL se trasladaron a la carpeta hermana ../NexOrder-WS.
La fuente de verdad del esquema es [DATABASE.md de NexOrder-WS](https://github.com/Yahir019cx/NexOrder-WS/blob/main/docs/DATABASE.md).
La base local NexOrderPro se conserva; este repositorio solo contiene Flutter.

## Estado del análisis inicial — 2026-12-01 (histórico)

**En el análisis inicial no había base de datos implementada.** No se encontraron
scripts SQL, migraciones, entidades ORM, conexión SQL Server, repositorio de datos,
serializadores JSON o llamadas API de negocio. Los modelos descritos a continuación
son clases Dart y listas de demostración, no tablas SQL ni DTO confirmados.

SQL Server es el motor previsto por el usuario. Existe un resumen de diseño en la
conversación histórica [Backend NestJS Modular Setup](https://chatgpt.com/c/69de8cae-9ac0-83e8-9fb9-7c15c11e0c4f),
documentado más abajo sin atribuirle existencia física. No se accedió a un servidor.

## Modelos implementados en Flutter

Todos se ubican en `lib/core/models/`. Los campos de los modelos son `final`, pero
las listas no constituyen almacenamiento inmutable o transaccional.

| Modelo y archivo | Campos y tipos | Comportamiento |
| --- | --- | --- |
| `ProductModel`, `product_model.dart` | `id: int`, `name: String`, `description: String`, `price: double`, `category: String`, `isActive: bool` | Descripción vacía y activo por defecto; `copyWith` conserva ID |
| `InventoryItem`, `inventory_model.dart` | `id: int`, `name: String`, `category: String`, `quantity: int`, `unit: String`, `lowStockThreshold: int` | Umbral por defecto 5; `isLowStock` cuando cantidad ≤ umbral; `copyWith` |
| `UserModel`, `user_model.dart` | `id: int`, `name: String`, `role: UserRole`, `isActive: bool` | Activo por defecto; `copyWith`; no usuario de login, contraseña o tenant |
| `TableModel`, `table_model.dart` | `id: int`, `name: String`, `capacity: int`, `status: TableStatus`, `items: List<OrderItem>` | Items vacíos por defecto; sin cuenta/venta independiente ni `copyWith` |
| `OrderItem`, `table_model.dart` | `name: String`, `quantity: int`, `unitPrice: double` | Getter `total = quantity * unitPrice`; no ID de producto/detalle |
| `ClosedAccount`, `cashier_model.dart` | `id: int`, `tableName: String`, `total: double`, `cashAmount: double`, `cardAmount: double`, `closedAt: DateTime` | Solo resumen de cierre; no lista de productos, mesero, ticket o venta enlazada |

Enumeraciones:

- `UserRole`: `admin`, `mesero`. Son valores de presentación, sin permisos efectivos.
- `TableStatus`: `available`, `occupied`, `billRequested`; etiquetas Disponible,
  Ocupada y Cuenta pedida, con colores verde, rojo y ámbar.
- `PaymentMethod`: `cash`, `card`, `mixed`; declarado pero no conectado a un flujo
  de cobro ni a un campo del modelo `ClosedAccount`.

Datos de demo:

| Lista | Contenido inicial |
| --- | --- |
| `initialMockProducts` | 16 productos; categorías Bebidas, Botellas, Alimentos y Mixología |
| `initialMockInventory` | 17 artículos; categorías Botellas, Refrescos, Mixología y Cerveza |
| `initialMockUsers` | 6 usuarios con roles admin/mesero |
| `mockTables` | 6 mesas, estados y consumos prefijados |
| `initialMockAccounts` | 11 cuentas; fechas construidas respecto de `DateTime.now()` al cargar el módulo |

Las altas locales de productos, artículos y usuarios usan
`DateTime.now().millisecondsSinceEpoch` como ID. No hay secuencia de servidor,
garantía distribuida de unicidad ni compatibilidad probada con IDs SQL históricos.

## Relaciones que sí representa el código

```text
TableModel 1 ── contiene ── 0..n OrderItem
ProductModel ── categoría por texto (sin entidad Category)
InventoryItem ── categoría por texto (catálogo independiente de Productos)
UserModel ── UserRole (enum local)
ClosedAccount ── nombre de mesa por texto (sin FK a TableModel)
```

No existe relación por ID entre producto y consumo, producto e inventario,
mesa y cuenta cerrada, usuario y venta, ni entre empresa y datos. Que dos objetos
tengan el mismo nombre no crea integridad referencial. Tampoco hay entidades de
comanda, pago, corte, impresora o empresa en Dart.

## Diseño SQL recuperado de Restaurant — histórico no verificado

El asistente de ChatGPT presentó un resumen de «tablas creadas» por schemas. Se
conserva para continuidad porque usa nombres concretos existentes en esa fuente;
**no es inventario de tablas verificadas en SQL Server**. No hay DDL completo ni
evidencia de ejecución para las 15 tablas. No ejecutar migraciones a partir de este
resumen. No inferir nulabilidad, índices, tipos, defaults o cascadas no mostrados.

| Schema y tabla citada | Campos enumerados en el resumen histórico |
| --- | --- |
| `core.XINT_Empresa` | `idEmpresa`, `nombre`, `direccion`, `activo`, `createdAt`, `updatedAt` |
| `core.XINT_Usuario` | `idUsuario`, `nombre`, `idEmpresa`, `idRol`, `activo`, `createdAt`, `updatedAt` |
| `core.XINT_Rol` | `idRol`, `nombre`, `activo`, `createdAt`, `updatedAt` |
| `core.XINT_Impresora` | `idImpresora`, `nombre`, `area`, `idEmpresa`, `createdBy`, `activa`, `createdAt` |
| `security.XINT_UsuarioAuth` | `idUsuario`, `usuario`, `passwordHash`, `passwordSalt`, `createdAt`, `updatedAt` |
| `catalogo.XINT_Categoria` | `idCategoria`, `nombre`, `idEmpresa`, `createdBy`, `activo`, `createdAt` |
| `catalogo.XINT_Producto` | `idProducto`, `nombre`, `descripcion`, `precio`, `idCategoria`, `idEmpresa`, `createdBy`, `activo`, `createdAt` |
| `catalogo.XINT_MetodoPago` | `idMetodoPago`, `nombre`, `idEmpresa`, `activo`, `createdAt` |
| `ventas.XINT_Mesa` | `idMesa`, `nombre`, `numero`, `idEmpresa`, `createdAt` |
| `ventas.XINT_Venta` | `idVenta`, `idEmpresa`, `idUsuario`, `idMesa`, `estado`, `total`, `noTicket`, `createdAt`, `closedAt` |
| `ventas.XINT_VentaDetalle` | `idVentaDetalle`, `idVenta`, `nombreProducto`, `precio`, `cantidad` |
| `ventas.XINT_VentaPago` | `idVentaPago`, `idVenta`, `idMetodoPago`, `monto`, `createdAt` |
| `inventario.XINT_Inventario` | `idInventario`, `idEmpresa`, `lastModified` |
| `inventario.XINT_InventarioDetalle` | `idInventarioDetalle`, `idInventario`, `nombreProducto`, `descripcion`, `cantidad`, `idCategoria`, `createdAt` |
| `ventas.XINT_Corte` | `idCorte`, `idEmpresa`, `fecha`, `totalVentas`, `totalTransacciones`, `createdBy`, `createdAt` |

Relaciones **descritas en el chat**, pendientes de contrastar con DDL real:

- Usuario → Empresa y Rol; autenticación separada con `idUsuario` como PK/FK.
- Categoría, Producto, MétodoPago e Impresora se asocian a Empresa.
- Producto → Categoría; algunos registros tienen `createdBy` referido a Usuario.
- Mesa → Empresa; Venta → Empresa, Usuario y Mesa.
- VentaDetalle y VentaPago → Venta; VentaPago → MétodoPago.
- Inventario → Empresa; InventarioDetalle → Inventario y Categoría.
- Corte → Empresa y Usuario creador. No se muestra FK de Corte a cada Venta.

El resumen llama global al catálogo de roles e incluye cocina/barra como ejemplos;
Flutter solo implementa los dos roles admin/mesero. El detalle de venta se plantea
como snapshot de nombre y precio, sin `idProducto` en los campos mostrados. Los
estados de venta citados son `open`, `paying`, `closed`, `cancelled`; no hay máquina
de estados ni constraints verificadas. No equiparar estos estados con `TableStatus`.

### DDL de Corte mostrado en el chat

Es el único fragmento de creación SQL completo visible en los turnos recuperados:

- `idCorte`: `UNIQUEIDENTIFIER`, PK, default `NEWSEQUENTIALID()`.
- `idEmpresa`: `UNIQUEIDENTIFIER NOT NULL`, FK a `core.XINT_Empresa(idEmpresa)`.
- `fecha`: `DATE NOT NULL`.
- `totalVentas`: `DECIMAL(10,2) NOT NULL DEFAULT 0`.
- `totalTransacciones`: `INT NOT NULL DEFAULT 0`.
- `createdBy`: `UNIQUEIDENTIFIER NOT NULL`, FK a `core.XINT_Usuario(idUsuario)`.
- `createdAt`: `DATETIME2 NOT NULL DEFAULT GETDATE()`.
- Unicidad de `(idEmpresa, fecha)`.

Esto documenta el **diseño propuesto en la conversación**, no una tabla ejecutada.
El usuario pidió primero la tabla y pospuso SP. El procedimiento de ejemplo dado
por el asistente usaba fecha de creación de venta; no está aprobado como regla
definitiva. Antes de implementar, resolver fecha de cierre vs apertura y jornada
nocturna. No se verificó ningún procedimiento almacenado.

## Diferencias y verificaciones necesarias antes de integrar

1. Obtener el repositorio backend y el DDL/migraciones reales, con versión y entorno
   identificados, sin traer credenciales a estos documentos.
2. Contrastar IDs: Flutter usa enteros locales; Corte histórico usa UUID y las
   demás tablas no tienen tipos completos en el resumen recuperado.
3. Resolver diferencias de campos: capacidad/estado de mesa, stock mínimo/unidad,
   actividad de producto y estructura de cuentas cerradas no coinciden uno a uno
   con el resumen SQL. No realizar mapeos implícitos.
4. Verificar aislamiento por empresa en FK, consultas y permisos: tener `idEmpresa`
   en un esquema histórico no garantiza aislamiento ni consistencia entre tenants.
5. Confirmar precisión monetaria, moneda y redondeo. Los `double` actuales y vistas
   de importes sin decimales no establecen una política financiera.
6. Definir contratos API y serialización una vez conocidas las entidades reales.
   No generar endpoints, DTO o SP supuestos a partir de nombres de clases Dart.

Reglas operativas y decisiones pendientes: [BUSINESS_RULES.md](BUSINESS_RULES.md).
