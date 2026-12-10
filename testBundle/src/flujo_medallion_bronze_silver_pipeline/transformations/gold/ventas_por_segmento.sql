-- Capa gold: ventas por segmento de cliente
-- Origen: workspace.silver.ventasdata unida con workspace.silver.clientes
-- Responde: ¿qué segmento de clientes (Mayorista/Retail) genera más venta y margen?
CREATE OR REFRESH MATERIALIZED VIEW workspace.gold.ventas_por_segmento
COMMENT 'Gold: ventas por segmento de cliente (join de ventas con clientes). Transacciones, venta neta y margen por segmento. Origen: workspace.silver.ventasdata + workspace.silver.clientes.'
AS
SELECT
  c.Segmento AS Segmento,
  COUNT(*) AS Transacciones,
  ROUND(SUM(v.VentaNeta), 2) AS VentaNetaTotal,
  ROUND(SUM(v.Margen), 2) AS MargenTotal,
  COUNT(DISTINCT v.Cliente) AS Clientes
FROM workspace.silver.ventasdata v
JOIN workspace.silver.clientes c ON v.Cliente = c.ClienteKey
GROUP BY ALL