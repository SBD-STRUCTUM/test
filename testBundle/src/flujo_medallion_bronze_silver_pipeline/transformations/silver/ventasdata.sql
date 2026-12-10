-- Capa silver: ventas validadas y estandarizadas
-- Origen: bronze.ventasdata (dato crudo, sin transformar)
-- Transformaciones: Fecha bigint (yyyymmdd) -> DATE, decimales a DECIMAL(18,2),
-- textos con TRIM, moneda en mayúsculas, deduplicación por VentaID.
CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :silver_schema || '.ventasdata') (
  CONSTRAINT clave_venta_no_nula EXPECT (VentaID IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT monto_bruto_consistente EXPECT (ABS(VentaBruta - Cantidad * PrecioUnitario) <= 1) ON VIOLATION DROP ROW,
  CONSTRAINT monto_neto_consistente EXPECT (ABS(VentaNeta - (VentaBruta - DescuentoValor)) <= 1) ON VIOLATION DROP ROW
)
COMMENT 'Silver: ventas validadas y estandarizadas. Fecha convertida a DATE, deduplicadas por VentaID, montos verificados (VentaBruta = Cantidad*PrecioUnitario, VentaNeta = VentaBruta - DescuentoValor). Origen: bronze.ventasdata.'
AS
SELECT
  TRIM(VentaID) AS VentaID,
  to_date(CAST(Fecha AS STRING), 'yyyyMMdd') AS Fecha,
  TRIM(Cliente) AS Cliente,
  TRIM(Producto) AS Producto,
  TRIM(Geografia) AS Geografia,
  TRIM(Canal) AS Canal,
  TRIM(Vendedor) AS Vendedor,
  TRIM(CondicionPago) AS CondicionPago,
  CAST(Cantidad AS INT) AS Cantidad,
  ROUND(CAST(PrecioUnitario AS DECIMAL(18,2)), 2) AS PrecioUnitario,
  ROUND(CAST(DescuentoPct AS DECIMAL(5,2)), 2) AS DescuentoPct,
  ROUND(CAST(VentaBruta AS DECIMAL(18,2)), 2) AS VentaBruta,
  ROUND(CAST(DescuentoValor AS DECIMAL(18,2)), 2) AS DescuentoValor,
  ROUND(CAST(VentaNeta AS DECIMAL(18,2)), 2) AS VentaNeta,
  ROUND(CAST(CostoTotal AS DECIMAL(18,2)), 2) AS CostoTotal,
  ROUND(CAST(Margen AS DECIMAL(18,2)), 2) AS Margen,
  UPPER(TRIM(Moneda)) AS Moneda
FROM IDENTIFIER(:catalog || '.bronze.ventasdata')
WHERE VentaID IS NOT NULL AND Fecha IS NOT NULL
QUALIFY ROW_NUMBER() OVER (PARTITION BY VentaID ORDER BY Fecha DESC) = 1