-- 01_create_schemas.sql
-- Finalidade: criar os schemas lógicos do Data Warehouse no banco PostgreSQL.
--   - staging: recebe os dados exatamente como exportados pelo ETL em Python.
--   - dw: armazena o modelo dimensional (dimensões e tabelas fato).

CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dw;
