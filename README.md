##  Diagnóstico, Perfilado y Tratamiento de Calidad

A través de las herramientas de calidad y perfilado de Power Query se identificaron y resolvieron las inconsistencias del origen:

### 1. Tabla Dim_Clientes (12 ➔ 11 registros)
* **Duplicados:** Se eliminó 1 registro repetido aplicando `Table.Distinct` sobre la columna `id_cliente` para garantizar la unicidad de la Clave Primaria (PK) necesaria para las relaciones 1:N del modelo.
* **Nulos en ciudad:** Se imputó con `"Sin Dato"` en lugar de descartar la fila, ya que un cliente sin ubicación registrada sigue siendo una entidad válida con compras asociadas.
* **Nulos en email:** Se reemplazó por `"sin_email@techstore.com"` para preservar la integridad de los filtros visuales sin perder información de ventas.

### 2. Tabla Dim_Productos (13 ➔ 12 registros)
* **Duplicados:** Se eliminó el registro duplicado correspondiente a `id_producto = 103` sobre la columna `id_producto`.
* **Nulos en categoria:** Se reemplazó por `"Sin Categoría"` para no descartar el producto del catálogo general.
* **Nulos en precio:** Se auditó y normalizó para asegurar que las métricas de facturación no calculen operaciones inválidas.

### 3. Validación Final de Filas y Tipos de Datos
* **Conteo verificado:** `Dim_Clientes` (11 filas), `Dim_Productos` (12 filas), `Dim_Categorias` (4 filas) y `Fact_Ventas` (50 filas).
* **Tipos asignados:** 
  * Identificadores (`id_cliente`, `id_producto`, `id_venta`, `id_categoria`): `Int64.Type` (Número entero).
  * Fechas (`fecha_venta`, `fecha_registro`): `type date` (Fecha) para habilitar inteligencia de tiempo en DAX.
  * Valores monetarios (`precio`, `costo`, `total_venta`, `descuento`): `type number` (Número decimal).
  * Textos (`nombre`, `categoria`, `canal`, `email`, `ciudad`, `pais`): `type text`.

---

##  Enriquecimiento Dimensional (Merge en Fact_Ventas)

* **Operación:** Se combinó `Fact_Ventas` con `Dim_Productos` mediante una unión *Left Outer Join* sobre `id_producto`.
* **Justificación técnica:** Se expandieron exclusivamente los campos `nombre_producto` y `categoria`. Esto permite analizar transacciones por atributos descriptivos del producto directamente en la tabla transaccional optimizando la memoria y la claridad del modelo.
