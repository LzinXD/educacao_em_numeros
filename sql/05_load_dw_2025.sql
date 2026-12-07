-- 05_load_dw_2025.sql
-- Finalidade: popular as dimensões e tabelas fato do schema `dw` a partir
-- das tabelas da camada `staging` referentes ao Censo Escolar 2025 (MA).
-- O script é idempotente (usa ON CONFLICT DO UPDATE) para permitir reprocessamento seguro.

-- ============================================================================
-- 1. DIMENSÕES
-- ============================================================================

INSERT INTO dw.dim_tempo (nu_ano_censo)
SELECT DISTINCT nu_ano_censo
FROM staging.escolas_ma_2025
ON CONFLICT (nu_ano_censo) DO NOTHING;

INSERT INTO dw.dim_municipio (co_municipio, no_municipio, co_uf, sg_uf)
SELECT DISTINCT
    co_municipio,
    no_municipio,
    co_uf,
    sg_uf
FROM staging.escolas_ma_2025
ON CONFLICT (co_municipio) DO UPDATE SET
    no_municipio = EXCLUDED.no_municipio,
    co_uf = EXCLUDED.co_uf,
    sg_uf = EXCLUDED.sg_uf;

INSERT INTO dw.dim_rede_ensino (tp_dependencia, ds_dependencia, co_rede, ds_rede)
VALUES
    (1, 'Federal',   1, 'Pública'),
    (2, 'Estadual',  1, 'Pública'),
    (3, 'Municipal', 1, 'Pública'),
    (4, 'Privada',   2, 'Privada')
ON CONFLICT (tp_dependencia) DO UPDATE SET
    ds_dependencia = EXCLUDED.ds_dependencia,
    co_rede = EXCLUDED.co_rede,
    ds_rede = EXCLUDED.ds_rede;

INSERT INTO dw.dim_escola (
    co_entidade,
    co_municipio,
    tp_dependencia,
    tp_localizacao,
    ds_localizacao,
    tp_situacao_funcionamento,
    ds_situacao_funcionamento
)
SELECT
    e.co_entidade,
    e.co_municipio,
    e.tp_dependencia,
    e.tp_localizacao,
    CASE e.tp_localizacao
        WHEN 1 THEN 'Urbana'
        WHEN 2 THEN 'Rural'
    END AS ds_localizacao,
    e.tp_situacao_funcionamento,
    CASE e.tp_situacao_funcionamento
        WHEN 1 THEN 'Em Atividade'
        WHEN 2 THEN 'Paralisada'
        WHEN 3 THEN 'Extinta no ano do Censo'
        WHEN 4 THEN 'Extinta em anos anteriores'
    END AS ds_situacao_funcionamento
FROM staging.escolas_ma_2025 AS e
ON CONFLICT (co_entidade) DO UPDATE SET
    co_municipio = EXCLUDED.co_municipio,
    tp_dependencia = EXCLUDED.tp_dependencia,
    tp_localizacao = EXCLUDED.tp_localizacao,
    ds_localizacao = EXCLUDED.ds_localizacao,
    tp_situacao_funcionamento = EXCLUDED.tp_situacao_funcionamento,
    ds_situacao_funcionamento = EXCLUDED.ds_situacao_funcionamento;

-- ============================================================================
-- 2. TABELAS FATO
-- ============================================================================

INSERT INTO dw.fato_infraestrutura (
    nu_ano_censo,
    co_entidade,
    tp_situacao_funcionamento,
    in_internet,
    in_biblioteca_sala_leitura,
    in_laboratorio_informatica,
    in_agua_potavel,
    in_agua_rede_publica,
    in_agua_poco_artesiano,
    in_agua_cacimba,
    in_agua_fonte_rio,
    in_agua_inexistente,
    in_agua_carro_pipa,
    in_energia_rede_publica,
    in_energia_gerador_fossil,
    in_energia_renovavel,
    in_energia_inexistente,
    in_esgoto_rede_publica,
    in_esgoto_fossa_septica,
    in_esgoto_fossa_comum,
    in_esgoto_inexistente
)
SELECT
    nu_ano_censo,
    co_entidade,
    tp_situacao_funcionamento,
    in_internet,
    in_biblioteca_sala_leitura,
    in_laboratorio_informatica,
    in_agua_potavel,
    in_agua_rede_publica,
    in_agua_poco_artesiano,
    in_agua_cacimba,
    in_agua_fonte_rio,
    in_agua_inexistente,
    in_agua_carro_pipa,
    in_energia_rede_publica,
    in_energia_gerador_fossil,
    in_energia_renovavel,
    in_energia_inexistente,
    in_esgoto_rede_publica,
    in_esgoto_fossa_septica,
    in_esgoto_fossa_comum,
    in_esgoto_inexistente
FROM staging.escolas_ma_2025
ON CONFLICT (nu_ano_censo, co_entidade) DO UPDATE SET
    tp_situacao_funcionamento = EXCLUDED.tp_situacao_funcionamento,
    in_internet = EXCLUDED.in_internet,
    in_biblioteca_sala_leitura = EXCLUDED.in_biblioteca_sala_leitura,
    in_laboratorio_informatica = EXCLUDED.in_laboratorio_informatica,
    in_agua_potavel = EXCLUDED.in_agua_potavel,
    in_agua_rede_publica = EXCLUDED.in_agua_rede_publica,
    in_agua_poco_artesiano = EXCLUDED.in_agua_poco_artesiano,
    in_agua_cacimba = EXCLUDED.in_agua_cacimba,
    in_agua_fonte_rio = EXCLUDED.in_agua_fonte_rio,
    in_agua_inexistente = EXCLUDED.in_agua_inexistente,
    in_agua_carro_pipa = EXCLUDED.in_agua_carro_pipa,
    in_energia_rede_publica = EXCLUDED.in_energia_rede_publica,
    in_energia_gerador_fossil = EXCLUDED.in_energia_gerador_fossil,
    in_energia_renovavel = EXCLUDED.in_energia_renovavel,
    in_energia_inexistente = EXCLUDED.in_energia_inexistente,
    in_esgoto_rede_publica = EXCLUDED.in_esgoto_rede_publica,
    in_esgoto_fossa_septica = EXCLUDED.in_esgoto_fossa_septica,
    in_esgoto_fossa_comum = EXCLUDED.in_esgoto_fossa_comum,
    in_esgoto_inexistente = EXCLUDED.in_esgoto_inexistente;

INSERT INTO dw.fato_matriculas (
    nu_ano_censo,
    co_entidade,
    qt_mat_bas,
    qt_mat_inf,
    qt_mat_fund,
    qt_mat_med,
    qt_mat_prof,
    qt_mat_eja,
    qt_mat_esp
)
SELECT
    nu_ano_censo,
    co_entidade,
    qt_mat_bas,
    qt_mat_inf,
    qt_mat_fund,
    qt_mat_med,
    qt_mat_prof,
    qt_mat_eja,
    qt_mat_esp
FROM staging.matriculas_ma_2025
ON CONFLICT (nu_ano_censo, co_entidade) DO UPDATE SET
    qt_mat_bas = EXCLUDED.qt_mat_bas,
    qt_mat_inf = EXCLUDED.qt_mat_inf,
    qt_mat_fund = EXCLUDED.qt_mat_fund,
    qt_mat_med = EXCLUDED.qt_mat_med,
    qt_mat_prof = EXCLUDED.qt_mat_prof,
    qt_mat_eja = EXCLUDED.qt_mat_eja,
    qt_mat_esp = EXCLUDED.qt_mat_esp;

INSERT INTO dw.fato_docentes (
    nu_ano_censo,
    co_entidade,
    qt_doc_bas
)
SELECT
    nu_ano_censo,
    co_entidade,
    qt_doc_bas
FROM staging.docentes_ma_2025
ON CONFLICT (nu_ano_censo, co_entidade) DO UPDATE SET
    qt_doc_bas = EXCLUDED.qt_doc_bas;
