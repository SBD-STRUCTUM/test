-- Capa silver: clientes estandarizados y deduplicados
-- Origen: ${catalog}.bronze.clientes (dato crudo, sin transformar)
-- Transformaciones: textos con TRIM, deduplicación por ClienteKey.
CREATE OR REFRESH MATERIALIZED VIEW ${catalog}.${silver_schema}.clientes (
  CONSTRAINT clave_cliente_no_nula EXPECT (ClienteKey IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'Silver: clientes estandarizados, deduplicados por ClienteKey. Origen: ${catalog}.bronze.clientes.'
AS
SELECT
  TRIM(ClienteKey) AS ClienteKey,
  TRIM(ClienteTexto) AS ClienteTexto,
  TRIM(Segmento) AS Segmento,
  TRIM(Ciudad) AS Ciudad
FROM ${catalog}.bronze.clientes
WHERE ClienteKey IS NOT NULL
QUALIFY ROW_NUMBER() OVER (PARTITION BY ClienteKey ORDER BY Ciudad) = 1