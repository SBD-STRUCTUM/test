-- Capa gold: evolución mensual de las ventas
-- Origen: silver.ventasdata (ventas validadas)
-- Responde: ¿cómo evoluciona la venta bruta, la venta neta y el margen mes a mes?
CREATE OR REFRESH MATERIALIZED VIEW IDENTIFIER(:catalog || '.' || :gold_schema || '.ventas_por_mes')
COMMENT 'Gold: resumen mensual de ventas. Transacciones, venta bruta, descuentos, venta neta, costo y margen por mes. Origen: silver.ventasdata.'
AS
SELECT
  CAST(date_trunc('month', Fecha) AS DATE) AS Mes,
  COUNT(*) AS Transacciones,
  ROUND(SUM(VentaBruta), 2) AS VentaBrutaTotal,
  ROUND(SUM(DescuentoValor), 2) AS DescuentoTotal,
  ROUND(SUM(VentaNeta), 2) AS VentaNetaTotal,
  ROUND(SUM(CostoTotal), 2) AS CostoTotal,
  ROUND(SUM(Margen), 2) AS MargenTotal
FROM IDENTIFIER(:catalog || '.' || :silver_schema || '.ventasdata')
GROUP BY ALL