CREATE OR REPLACE TABLE `brandes.brandes_bucket_1_staging.staging_desnormalizado`
PARTITION BY (fecha_pedido)
CLUSTER BY ID_cliente, codigo_producto
AS
SELECT
  --- Información del Cliente y Vendedor ---
  c.customerNumber      AS ID_cliente,
  c.customerName        AS nombre_cliente,
  c.contactFirstName    AS nombre_contacto,
  c.contactLastName     AS apellido_contacto,
  c.phone               AS telefono_cliente,
  c.addressLine1        AS direccion_cliente,
  c.city                AS ciudad_cliente,
  c.country             AS pais_cliente,
  e.employeeNumber      AS ID_empleado,
  e.firstName           AS nombre_empleado,
  e.lastName            AS apellido_empleado,
  e.email               AS email_empleado,
  o.city                AS ciudad_oficina,
  o.phone               AS telefono_oficina,
  o.country             AS pais_oficina,

  --- Información del Pedido ---
  ord.orderNumber       AS ID_pedido,
  ord.orderDate         AS fecha_pedido,
  ord.requiredDate      AS fecha_requerida,
  ord.shippedDate       AS fecha_envio,
  ord.status            AS estado_pedido,
  ord.comments          AS comentarios,

  --- Información del Producto ---
  p.productCode         AS codigo_producto,
  p.productName         AS nombre_producto,
  p.productLine         AS linea_producto,
  p.productDescription  AS descripcion_producto,
  pl.textDescription    AS descripcion_linea_producto,
  p.productVendor       AS proveedor_producto,
  p.quantityInStock     AS stock,

  -- Detalles del Pedido y Precios
  od.quantityOrdered    AS cantidad_ordenada,
  od.priceEach          AS precio_unitario_venta,
  SAFE_MULTIPLY(od.quantityOrdered, od.priceEach)        AS total_venta,
  SAFE_SUBTRACT(p.MSRP, p.buyPrice)                      AS margen_ganancia_unitario

FROM
  `brandes.brandes_bucket_1_raw.orders_raw`       AS ord
LEFT JOIN
  `brandes.brandes_bucket_1_raw.customers_raw`    AS c
    ON ord.customerNumber = c.customerNumber
LEFT JOIN
  `brandes.brandes_bucket_1_raw.employees_raw`    AS e
    ON c.salesRepEmployeeNumber = e.employeeNumber
LEFT JOIN
  `brandes.brandes_bucket_1_raw.offices_raw`      AS o
    ON e.officeCode = o.officeCode
LEFT JOIN
  `brandes.brandes_bucket_1_raw.orderdetails_raw` AS od
    ON ord.orderNumber = od.orderNumber
LEFT JOIN
  `brandes.brandes_bucket_1_raw.products_raw`     AS p
    ON od.productCode = p.productCode
LEFT JOIN
  `brandes.brandes_bucket_1_raw.productlines_raw` AS pl
    ON p.productLine = pl.productLine