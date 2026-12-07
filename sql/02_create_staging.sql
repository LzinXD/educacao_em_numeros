-- 02_create_staging.sql
-- Finalidade: criar as tabelas da camada de staging para os CSVs processados
-- do Censo Escolar 2025 (Maranhão).
-- Observação: staging não possui chaves estrangeiras para facilitar carga,
-- auditoria de contagens e reprocessamento.

CREATE TABLE IF NOT EXISTS staging.escolas_ma_2025 (
    nu_ano_censo                SMALLINT NOT NULL,
    sg_uf                       CHAR(2) NOT NULL,
    co_uf                       CHAR(2) NOT NULL,
    no_municipio                VARCHAR(100) NOT NULL,
    co_municipio                CHAR(7) NOT NULL,
    co_entidade                 CHAR(8) NOT NULL,
    co_rede                     SMALLINT NOT NULL,
    tp_dependencia              SMALLINT NOT NULL,
    tp_localizacao              SMALLINT NOT NULL,
    tp_situacao_funcionamento   SMALLINT NOT NULL,
    in_agua_potavel             SMALLINT,
    in_agua_rede_publica        SMALLINT,
    in_agua_poco_artesiano      SMALLINT,
    in_agua_cacimba             SMALLINT,
    in_agua_fonte_rio           SMALLINT,
    in_agua_inexistente         SMALLINT,
    in_agua_carro_pipa          SMALLINT,
    in_energia_rede_publica     SMALLINT,
    in_energia_gerador_fossil   SMALLINT,
    in_energia_renovavel        SMALLINT,
    in_energia_inexistente      SMALLINT,
    in_esgoto_rede_publica      SMALLINT,
    in_esgoto_fossa_septica     SMALLINT,
    in_esgoto_fossa_comum       SMALLINT,
    in_esgoto_inexistente       SMALLINT,
    in_biblioteca_sala_leitura  SMALLINT,
    in_laboratorio_informatica  SMALLINT,
    in_internet                 SMALLINT
);

CREATE TABLE IF NOT EXISTS staging.matriculas_ma_2025 (
    nu_ano_censo    SMALLINT NOT NULL,
    sg_uf           CHAR(2) NOT NULL,
    co_uf           CHAR(2) NOT NULL,
    no_municipio    VARCHAR(100) NOT NULL,
    co_municipio    CHAR(7) NOT NULL,
    co_entidade     CHAR(8) NOT NULL,
    qt_mat_bas      INTEGER,
    qt_mat_inf      INTEGER,
    qt_mat_fund     INTEGER,
    qt_mat_med      INTEGER,
    qt_mat_prof     INTEGER,
    qt_mat_eja      INTEGER,
    qt_mat_esp      INTEGER
);

CREATE TABLE IF NOT EXISTS staging.docentes_ma_2025 (
    nu_ano_censo    SMALLINT NOT NULL,
    sg_uf           CHAR(2) NOT NULL,
    co_uf           CHAR(2) NOT NULL,
    no_municipio    VARCHAR(100) NOT NULL,
    co_municipio    CHAR(7) NOT NULL,
    co_entidade     CHAR(8) NOT NULL,
    qt_doc_bas      INTEGER
);
