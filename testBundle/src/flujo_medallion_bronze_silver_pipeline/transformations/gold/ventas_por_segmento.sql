-- Capa gold: ventas por segmento de cliente
-- Origen: ${catalog}.${silver_schema}.ventasdata unida con ${catalog}.${silver_schema}.clientes
-- Responde: ¿qué segmento de clientes (Mayorista/Retail) genera más venta y margen?
CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${gold_schema}.ventas_por_segmento
COMMENT 'Gold: ventas por segmento de cliente (join de ventas con clientes). Transacciones, venta neta y margen por segmento. Origen: ${catalog}.${silver_schema}.ventasdata + ${catalog}.${silver_schema}.clientes.'
AS
SELECT
  c.Segmento AS Segmento,
  COUNT(*) AS Transacciones,
  ROUND(SUM(v.VentaNeta), 2) AS VentaNetaTotal,
  ROUND(SUM(v.Margen), 2) AS MargenTotal,
  COUNT(DISTINCT v.Cliente) AS Clientes
FROM ${catalog}.${silver_schema}.ventasdata v
JOIN ${catalog}.${silver_schema}.clientes c ON v.Cliente = c.ClienteKey
GROUP BY ALL