-- 06_analises_2025.sql
-- Finalidade: consultas analíticas da Etapa 5 sobre o Data Warehouse (`dw`)
-- para o piloto do Censo Escolar 2025 no Maranhão.
--
-- Regras de interpretação adotadas:
--   1. Infraestrutura: indicadores percentuais consideram apenas escolas em atividade
--      (`tp_situacao_funcionamento = 1`, n = 11.219), evitando distorção pelas
--      2.007 escolas paralisadas/extintas que possuem valores NULL.
--   2. Matrículas: `qt_mat_prof`, `qt_mat_eja` e `qt_mat_esp` podem se sobrepor às
--      etapas regulares e a `qt_mat_bas`; são reportadas separadamente.
--   3. Ausências: as 96 escolas ativas sem linha em `fato_matriculas` e `fato_docentes`
--      não são convertidas em zero.

-- ============================================================================
-- 1. Panorama geral do estado (escolas por situação de funcionamento)
-- ============================================================================
SELECT
    e.tp_situacao_funcionamento,
    e.ds_situacao_funcionamento,
    COUNT(*) AS total_escolas,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_escolas
FROM dw.dim_escola AS e
GROUP BY e.tp_situacao_funcionamento, e.ds_situacao_funcionamento
ORDER BY e.tp_situacao_funcionamento;

-- ============================================================================
-- 2. Total de escolas por município (Top 10 maiores e 10 menores em atividade)
-- ============================================================================
-- Top 10 municípios com mais escolas em atividade
SELECT
    m.co_municipio,
    m.no_municipio,
    COUNT(*) AS total_escolas_cadastradas,
    COUNT(*) FILTER (WHERE e.tp_situacao_funcionamento = 1) AS escolas_em_atividade,
    COUNT(*) FILTER (WHERE e.tp_situacao_funcionamento IN (2, 3)) AS escolas_paralisadas_extintas
FROM dw.dim_escola AS e
JOIN dw.dim_municipio AS m ON m.co_municipio = e.co_municipio
GROUP BY m.co_municipio, m.no_municipio
ORDER BY escolas_em_atividade DESC, m.no_municipio
LIMIT 10;

-- 10 municípios com menos escolas em atividade
SELECT
    m.co_municipio,
    m.no_municipio,
    COUNT(*) AS total_escolas_cadastradas,
    COUNT(*) FILTER (WHERE e.tp_situacao_funcionamento = 1) AS escolas_em_atividade,
    COUNT(*) FILTER (WHERE e.tp_situacao_funcionamento IN (2, 3)) AS escolas_paralisadas_extintas
FROM dw.dim_escola AS e
JOIN dw.dim_municipio AS m ON m.co_municipio = e.co_municipio
GROUP BY m.co_municipio, m.no_municipio
ORDER BY escolas_em_atividade ASC, m.no_municipio
LIMIT 10;

-- ============================================================================
-- 3. Comparação entre escolas públicas e privadas (e dependência administrativa)
-- ============================================================================
SELECT
    r.ds_rede,
    r.ds_dependencia,
    COUNT(DISTINCT e.co_entidade) FILTER (WHERE e.tp_situacao_funcionamento = 1) AS escolas_ativas,
    COALESCE(SUM(fm.qt_mat_bas), 0) AS total_matriculas_bas,
    COALESCE(SUM(fd.qt_doc_bas), 0) AS total_docentes_bas
FROM dw.dim_escola AS e
JOIN dw.dim_rede_ensino AS r ON r.tp_dependencia = e.tp_dependencia
LEFT JOIN dw.fato_matriculas AS fm
    ON fm.co_entidade = e.co_entidade AND fm.nu_ano_censo = 2025
LEFT JOIN dw.fato_docentes AS fd
    ON fd.co_entidade = e.co_entidade AND fd.nu_ano_censo = 2025
GROUP BY r.ds_rede, r.tp_dependencia, r.ds_dependencia
ORDER BY r.tp_dependencia;

-- ============================================================================
-- 4. Matrículas por etapa de ensino e modalidades transversais (2025)
-- ============================================================================
SELECT
    COUNT(*) AS escolas_com_matricula,
    SUM(qt_mat_bas) AS total_mat_bas,
    SUM(qt_mat_inf) AS total_mat_inf,
    SUM(qt_mat_fund) AS total_mat_fund,
    SUM(qt_mat_med) AS total_mat_med,
    SUM(qt_mat_prof) AS total_mat_prof_sobreposicao,
    SUM(qt_mat_eja) AS total_mat_eja_sobreposicao,
    SUM(qt_mat_esp) AS total_mat_esp_transversal
FROM dw.fato_matriculas
WHERE nu_ano_censo = 2025;

-- ============================================================================
-- 5. Distribuição de matrículas e docentes por município (Top 10 e Bottom 10)
-- ============================================================================
-- Top 10 municípios por matrículas na Educação Básica
SELECT
    m.co_municipio,
    m.no_municipio,
    COUNT(DISTINCT fm.co_entidade) AS escolas_com_matricula,
    SUM(fm.qt_mat_bas) AS total_matriculas_bas,
    SUM(fd.qt_doc_bas) AS total_docentes_bas,
    ROUND(100.0 * SUM(fm.qt_mat_bas) / SUM(SUM(fm.qt_mat_bas)) OVER (), 2) AS pct_matriculas_estado
FROM dw.dim_municipio AS m
JOIN dw.dim_escola AS e ON e.co_municipio = m.co_municipio
JOIN dw.fato_matriculas AS fm ON fm.co_entidade = e.co_entidade AND fm.nu_ano_censo = 2025
LEFT JOIN dw.fato_docentes AS fd ON fd.co_entidade = e.co_entidade AND fd.nu_ano_censo = 2025
GROUP BY m.co_municipio, m.no_municipio
ORDER BY total_matriculas_bas DESC
LIMIT 10;

-- 10 municípios com menores totais de matrículas na Educação Básica
SELECT
    m.co_municipio,
    m.no_municipio,
    COUNT(DISTINCT fm.co_entidade) AS escolas_com_matricula,
    SUM(fm.qt_mat_bas) AS total_matriculas_bas,
    SUM(fd.qt_doc_bas) AS total_docentes_bas
FROM dw.dim_municipio AS m
JOIN dw.dim_escola AS e ON e.co_municipio = m.co_municipio
JOIN dw.fato_matriculas AS fm ON fm.co_entidade = e.co_entidade AND fm.nu_ano_censo = 2025
LEFT JOIN dw.fato_docentes AS fd ON fd.co_entidade = e.co_entidade AND fd.nu_ano_censo = 2025
GROUP BY m.co_municipio, m.no_municipio
ORDER BY total_matriculas_bas ASC, m.no_municipio
LIMIT 10;

-- ============================================================================
-- 6. Indicadores de infraestrutura escolar (escolas em atividade - Maranhão)
-- ============================================================================
SELECT
    COUNT(*) AS escolas_ativas_avaliadas,
    ROUND(100.0 * AVG(in_internet), 2) AS pct_internet,
    ROUND(100.0 * AVG(in_biblioteca_sala_leitura), 2) AS pct_biblioteca_sala_leitura,
    ROUND(100.0 * AVG(in_laboratorio_informatica), 2) AS pct_lab_informatica,
    ROUND(100.0 * AVG(in_agua_potavel), 2) AS pct_agua_potavel,
    ROUND(100.0 * AVG(in_agua_inexistente), 2) AS pct_sem_agua,
    ROUND(100.0 * AVG(in_energia_inexistente), 2) AS pct_sem_energia,
    ROUND(100.0 * AVG(in_esgoto_inexistente), 2) AS pct_sem_esgoto
FROM dw.fato_infraestrutura
WHERE nu_ano_censo = 2025
  AND tp_situacao_funcionamento = 1;

-- ============================================================================
-- 7. Comparação de infraestrutura por localização (Urbana vs. Rural)
-- ============================================================================
SELECT
    e.ds_localizacao,
    COUNT(*) AS escolas_ativas,
    ROUND(100.0 * AVG(fi.in_internet), 2) AS pct_internet,
    ROUND(100.0 * AVG(fi.in_biblioteca_sala_leitura), 2) AS pct_biblioteca_sala_leitura,
    ROUND(100.0 * AVG(fi.in_laboratorio_informatica), 2) AS pct_lab_informatica,
    ROUND(100.0 * AVG(fi.in_agua_potavel), 2) AS pct_agua_potavel,
    ROUND(100.0 * AVG(fi.in_esgoto_inexistente), 2) AS pct_sem_esgoto
FROM dw.fato_infraestrutura AS fi
JOIN dw.dim_escola AS e ON e.co_entidade = fi.co_entidade
WHERE fi.nu_ano_censo = 2025
  AND fi.tp_situacao_funcionamento = 1
GROUP BY e.tp_localizacao, e.ds_localizacao
ORDER BY e.tp_localizacao;

-- ============================================================================
-- 8. Municípios com maiores e menores indicadores de infraestrutura (Internet)
--    (Universo: escolas em atividade em 2025)
-- ============================================================================
-- Top 10 municípios com maior % de escolas ativas com internet
SELECT
    m.co_municipio,
    m.no_municipio,
    COUNT(*) AS escolas_ativas,
    SUM(fi.in_internet) AS escolas_com_internet,
    ROUND(100.0 * AVG(fi.in_internet), 2) AS pct_internet,
    ROUND(100.0 * AVG(fi.in_agua_potavel), 2) AS pct_agua_potavel,
    ROUND(100.0 * AVG(fi.in_biblioteca_sala_leitura), 2) AS pct_biblioteca
FROM dw.fato_infraestrutura AS fi
JOIN dw.dim_escola AS e ON e.co_entidade = fi.co_entidade
JOIN dw.dim_municipio AS m ON m.co_municipio = e.co_municipio
WHERE fi.nu_ano_censo = 2025
  AND fi.tp_situacao_funcionamento = 1
GROUP BY m.co_municipio, m.no_municipio
ORDER BY pct_internet DESC, escolas_ativas DESC, m.no_municipio
LIMIT 10;

-- 10 municípios com menor % de escolas ativas com internet
SELECT
    m.co_municipio,
    m.no_municipio,
    COUNT(*) AS escolas_ativas,
    SUM(fi.in_internet) AS escolas_com_internet,
    ROUND(100.0 * AVG(fi.in_internet), 2) AS pct_internet,
    ROUND(100.0 * AVG(fi.in_agua_potavel), 2) AS pct_agua_potavel,
    ROUND(100.0 * AVG(fi.in_biblioteca_sala_leitura), 2) AS pct_biblioteca
FROM dw.fato_infraestrutura AS fi
JOIN dw.dim_escola AS e ON e.co_entidade = fi.co_entidade
JOIN dw.dim_municipio AS m ON m.co_municipio = e.co_municipio
WHERE fi.nu_ano_censo = 2025
  AND fi.tp_situacao_funcionamento = 1
GROUP BY m.co_municipio, m.no_municipio
ORDER BY pct_internet ASC, escolas_ativas DESC, m.no_municipio
LIMIT 10;
