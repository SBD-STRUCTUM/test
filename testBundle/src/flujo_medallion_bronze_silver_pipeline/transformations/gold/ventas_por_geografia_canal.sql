-- Capa gold: desempeño de ventas por geografía y canal
-- Origen: silver.ventasdata (ventas validadas)
-- Responde: ¿qué regiones y canales venden más y con mejor margen?
CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :gold_schema || '.ventas_por_geografia_canal')
COMMENT 'Gold: ventas por geografía y canal. Transacciones, venta neta, margen y descuento promedio. Origen: silver.ventasdata.'
AS
SELECT
  Geografia,
  Canal,
  COUNT(*) AS Transacciones,
  ROUND(SUM(VentaNeta), 2) AS VentaNetaTotal,
  ROUND(SUM(Margen), 2) AS MargenTotal,
  ROUND(AVG(DescuentoPct), 2) AS DescuentoPromedio
FROM IDENTIFIER(:catalog || '.' || :silver_schema || '.ventasdata')
GROUP BY ALL