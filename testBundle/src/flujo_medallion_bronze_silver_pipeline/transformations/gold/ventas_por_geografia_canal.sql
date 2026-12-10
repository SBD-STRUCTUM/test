-- Capa gold: desempeño de ventas por geografía y canal
-- Origen: workspace.silver.ventasdata (ventas validadas)
-- Responde: ¿qué regiones y canales venden más y con mejor margen?
CREATE OR REFRESH MATERIALIZED VIEW workspace.gold.ventas_por_geografia_canal
COMMENT 'Gold: ventas por geografía y canal. Transacciones, venta neta, margen y descuento promedio. Origen: workspace.silver.ventasdata.'
AS
SELECT
  Geografia,
  Canal,
  COUNT(*) AS Transacciones,
  ROUND(SUM(VentaNeta), 2) AS VentaNetaTotal,
  ROUND(SUM(Margen), 2) AS MargenTotal,
  ROUND(AVG(DescuentoPct), 2) AS DescuentoPromedio
FROM workspace.silver.ventasdata
GROUP BY ALL