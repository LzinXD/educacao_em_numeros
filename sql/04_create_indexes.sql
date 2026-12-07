-- 04_create_indexes.sql
-- Finalidade: criar índices nas chaves estrangeiras e colunas de filtro
-- mais utilizadas nas consultas analíticas e no Power BI.

CREATE INDEX IF NOT EXISTS idx_dim_escola_municipio
    ON dw.dim_escola (co_municipio);

CREATE INDEX IF NOT EXISTS idx_dim_escola_dependencia
    ON dw.dim_escola (tp_dependencia);

CREATE INDEX IF NOT EXISTS idx_dim_escola_localizacao
    ON dw.dim_escola (tp_localizacao);

CREATE INDEX IF NOT EXISTS idx_dim_escola_situacao
    ON dw.dim_escola (tp_situacao_funcionamento);

CREATE INDEX IF NOT EXISTS idx_fato_infra_entidade
    ON dw.fato_infraestrutura (co_entidade);

CREATE INDEX IF NOT EXISTS idx_fato_infra_situacao
    ON dw.fato_infraestrutura (tp_situacao_funcionamento);

CREATE INDEX IF NOT EXISTS idx_fato_matriculas_entidade
    ON dw.fato_matriculas (co_entidade);

CREATE INDEX IF NOT EXISTS idx_fato_docentes_entidade
    ON dw.fato_docentes (co_entidade);
