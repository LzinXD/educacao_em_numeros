-- 03_create_dw.sql
-- Finalidade: criar as tabelas dimensionais e fato no schema `dw`,
-- com chaves primárias, estrangeiras e restrições de integridade.
-- Referência: docs/modelo_dados.md

-- ============================================================================
-- DIMENSÕES
-- ============================================================================

-- Granularidade: 1 linha por ano censitário.
CREATE TABLE IF NOT EXISTS dw.dim_tempo (
    nu_ano_censo    SMALLINT PRIMARY KEY,
    CONSTRAINT chk_dim_tempo_ano CHECK (nu_ano_censo BETWEEN 2020 AND 2030)
);

-- Granularidade: 1 linha por município (217 municípios no Maranhão).
CREATE TABLE IF NOT EXISTS dw.dim_municipio (
    co_municipio    CHAR(7) PRIMARY KEY,
    no_municipio    VARCHAR(100) NOT NULL,
    co_uf           CHAR(2) NOT NULL,
    sg_uf           CHAR(2) NOT NULL
);

-- Granularidade: 1 linha por categoria de dependência administrativa (1 a 4).
CREATE TABLE IF NOT EXISTS dw.dim_rede_ensino (
    tp_dependencia  SMALLINT PRIMARY KEY,
    ds_dependencia  VARCHAR(30) NOT NULL,
    co_rede         SMALLINT NOT NULL,
    ds_rede         VARCHAR(20) NOT NULL,
    CONSTRAINT chk_dim_rede_dep CHECK (tp_dependencia BETWEEN 1 AND 4),
    CONSTRAINT chk_dim_rede_co CHECK (co_rede IN (1, 2))
);

-- Granularidade: 1 linha por estabelecimento escolar (CO_ENTIDADE).
CREATE TABLE IF NOT EXISTS dw.dim_escola (
    co_entidade                 CHAR(8) PRIMARY KEY,
    co_municipio                CHAR(7) NOT NULL REFERENCES dw.dim_municipio (co_municipio),
    tp_dependencia              SMALLINT NOT NULL REFERENCES dw.dim_rede_ensino (tp_dependencia),
    tp_localizacao              SMALLINT NOT NULL,
    ds_localizacao              VARCHAR(20) NOT NULL,
    tp_situacao_funcionamento   SMALLINT NOT NULL,
    ds_situacao_funcionamento   VARCHAR(40) NOT NULL,
    CONSTRAINT chk_dim_escola_loc CHECK (tp_localizacao IN (1, 2)),
    CONSTRAINT chk_dim_escola_sit CHECK (tp_situacao_funcionamento BETWEEN 1 AND 4)
);

-- ============================================================================
-- TABELAS FATO
-- ============================================================================

-- Granularidade: 1 linha por escola por ano censitário.
-- Valores NULL em indicadores binários são preservados (escolas paralisadas/extintas).
CREATE TABLE IF NOT EXISTS dw.fato_infraestrutura (
    nu_ano_censo                SMALLINT NOT NULL REFERENCES dw.dim_tempo (nu_ano_censo),
    co_entidade                 CHAR(8) NOT NULL REFERENCES dw.dim_escola (co_entidade),
    tp_situacao_funcionamento   SMALLINT NOT NULL,
    in_internet                 SMALLINT,
    in_biblioteca_sala_leitura  SMALLINT,
    in_laboratorio_informatica  SMALLINT,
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
    PRIMARY KEY (nu_ano_censo, co_entidade),
    CONSTRAINT chk_fato_infra_sit CHECK (tp_situacao_funcionamento BETWEEN 1 AND 4),
    CONSTRAINT chk_in_internet CHECK (in_internet IN (0, 1)),
    CONSTRAINT chk_in_bib CHECK (in_biblioteca_sala_leitura IN (0, 1)),
    CONSTRAINT chk_in_lab CHECK (in_laboratorio_informatica IN (0, 1)),
    CONSTRAINT chk_in_agua_potavel CHECK (in_agua_potavel IN (0, 1)),
    CONSTRAINT chk_in_agua_rede CHECK (in_agua_rede_publica IN (0, 1)),
    CONSTRAINT chk_in_agua_poco CHECK (in_agua_poco_artesiano IN (0, 1)),
    CONSTRAINT chk_in_agua_cacimba CHECK (in_agua_cacimba IN (0, 1)),
    CONSTRAINT chk_in_agua_rio CHECK (in_agua_fonte_rio IN (0, 1)),
    CONSTRAINT chk_in_agua_inex CHECK (in_agua_inexistente IN (0, 1)),
    CONSTRAINT chk_in_agua_pipa CHECK (in_agua_carro_pipa IN (0, 1)),
    CONSTRAINT chk_in_energia_rede CHECK (in_energia_rede_publica IN (0, 1)),
    CONSTRAINT chk_in_energia_fossil CHECK (in_energia_gerador_fossil IN (0, 1)),
    CONSTRAINT chk_in_energia_renov CHECK (in_energia_renovavel IN (0, 1)),
    CONSTRAINT chk_in_energia_inex CHECK (in_energia_inexistente IN (0, 1)),
    CONSTRAINT chk_in_esgoto_rede CHECK (in_esgoto_rede_publica IN (0, 1)),
    CONSTRAINT chk_in_esgoto_septica CHECK (in_esgoto_fossa_septica IN (0, 1)),
    CONSTRAINT chk_in_esgoto_comum CHECK (in_esgoto_fossa_comum IN (0, 1)),
    CONSTRAINT chk_in_esgoto_inex CHECK (in_esgoto_inexistente IN (0, 1))
);

-- Granularidade: 1 linha por escola por ano com registro na tabela de matrículas.
-- Atenção: qt_mat_prof, qt_mat_eja e qt_mat_esp podem sobrepor etapas; não somar entre si.
CREATE TABLE IF NOT EXISTS dw.fato_matriculas (
    nu_ano_censo    SMALLINT NOT NULL REFERENCES dw.dim_tempo (nu_ano_censo),
    co_entidade     CHAR(8) NOT NULL REFERENCES dw.dim_escola (co_entidade),
    qt_mat_bas      INTEGER,
    qt_mat_inf      INTEGER,
    qt_mat_fund     INTEGER,
    qt_mat_med      INTEGER,
    qt_mat_prof     INTEGER,
    qt_mat_eja      INTEGER,
    qt_mat_esp      INTEGER,
    PRIMARY KEY (nu_ano_censo, co_entidade),
    CONSTRAINT chk_qt_mat_bas CHECK (qt_mat_bas >= 0),
    CONSTRAINT chk_qt_mat_inf CHECK (qt_mat_inf >= 0),
    CONSTRAINT chk_qt_mat_fund CHECK (qt_mat_fund >= 0),
    CONSTRAINT chk_qt_mat_med CHECK (qt_mat_med >= 0),
    CONSTRAINT chk_qt_mat_prof CHECK (qt_mat_prof >= 0),
    CONSTRAINT chk_qt_mat_eja CHECK (qt_mat_eja >= 0),
    CONSTRAINT chk_qt_mat_esp CHECK (qt_mat_esp >= 0)
);

-- Granularidade: 1 linha por escola por ano com registro na tabela de docentes.
CREATE TABLE IF NOT EXISTS dw.fato_docentes (
    nu_ano_censo    SMALLINT NOT NULL REFERENCES dw.dim_tempo (nu_ano_censo),
    co_entidade     CHAR(8) NOT NULL REFERENCES dw.dim_escola (co_entidade),
    qt_doc_bas      INTEGER,
    PRIMARY KEY (nu_ano_censo, co_entidade),
    CONSTRAINT chk_qt_doc_bas CHECK (qt_doc_bas >= 0)
);
