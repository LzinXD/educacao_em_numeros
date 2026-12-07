# Modelagem do Banco de Dados (Data Warehouse) — Piloto 2025

**Status:** proposta documentada para revisão antes da criação das tabelas físicas no PostgreSQL.  
**Base de referência:** arquivos processados em `data/processed/inep/2025/` (`escolas_ma_2025.csv`, `matriculas_ma_2025.csv`, `docentes_ma_2025.csv`), manifesto `etl_manifest.json` e documentação de variáveis em [`variaveis_candidatas_2025.md`](variaveis_candidatas_2025.md).

---

## 1. Requisitos de armazenamento e arquitetura de schemas

O banco de dados será implementado em **PostgreSQL** e dividido em dois *schemas* para separar a ingestão bruta do modelo analítico:

| Schema | Finalidade | Características |
|---|---|---|
| `staging` | Receber exatamente os dados exportados pelo ETL em Python (`escolas_ma_2025`, `matriculas_ma_2025`, `docentes_ma_2025`). | Sem chaves estrangeiras rígidas; facilita carga, auditoria, comparação de contagens e reprocessamento. |
| `dw` | Armazenar o modelo dimensional (dimensões e fatos) consumido por consultas SQL e Power BI. | Chaves primárias e estrangeiras explícitas, restrições `CHECK`, tipos padronizados e índices para consulta. |

### Regras gerais de tipagem e integridade

1. **Identificadores oficiais como texto:** `co_uf` (`CHAR(2)`), `co_municipio` (`CHAR(7)`) e `co_entidade` (`CHAR(8)`) são preservados como texto, evitando perda de zeros à esquerda ou conversões numéricas indevidas.
2. **Preservação de ausências (`NULL`):** valores em branco (como os indicadores de infraestrutura das 2.007 escolas paralisadas/extintas) e linhas ausentes (como as 96 escolas ativas sem linha em matrícula/docente) **não** são convertidos em zero.
3. **Indicadores binários como `SMALLINT` (`0` ou `1`):** seguem exatamente o dicionário do INEP (`0 - Não`, `1 - Sim`, `NULL` quando ausente), com restrição `CHECK (col IN (0, 1))`. Isso permite agregações diretas (`SUM`, `AVG`) em SQL sem ambiguidade.
4. **Medidas quantitativas:** armazenadas como `INTEGER` anulável com restrição `CHECK (col >= 0)`.

---

## 2. Decisões de modelagem frente aos dados reais

Ao confrontar a proposta inicial de modelo (presente em `CONTEXT.md` e `TASKS.md`) com os dados reais processados de 2025, aplicam-se os seguintes ajustes:

1. **Não criação de `dim_etapa_ensino` no piloto 2025:**  
   Na tabela `matriculas_ma_2025.csv`, os dados estão agregados por escola em colunas (`QT_MAT_BAS`, `QT_MAT_INF`, `QT_MAT_FUND`, `QT_MAT_MED`, `QT_MAT_PROF`, `QT_MAT_EJA`, `QT_MAT_ESP`). Conforme documentado em [`variaveis_candidatas_2025.md`](variaveis_candidatas_2025.md), as modalidades `QT_MAT_PROF`, `QT_MAT_EJA` e `QT_MAT_ESP` podem se sobrepor às etapas regulares e a `QT_MAT_BAS`. Transformar essas colunas em linhas ligadas a uma dimensão de etapa geraria risco de dupla contagem ao somar no Power BI. Portanto, `dw.fato_matriculas` mantém uma coluna por medida na granularidade escola + ano.
2. **Separação entre `dw.fato_infraestrutura`, `dw.fato_matriculas` e `dw.fato_docentes`:**  
   Em 2025, `escolas_ma_2025.csv` possui **13.226** escolas, enquanto `matriculas_ma_2025.csv` e `docentes_ma_2025.csv` possuem **11.123** escolas cada (há 2.007 escolas paralisadas/extintas e 96 ativas sem linha nesses dois arquivos). Manter três tabelas fato separadas evita criar linhas artificiais ou preencher ausências com zero.
3. **Inclusão de `tp_situacao_funcionamento` na `dw.fato_infraestrutura` e na `dw.dim_escola`:**  
   Como os indicadores de infraestrutura só estão preenchidos para escolas em atividade (`tp_situacao_funcionamento = 1`), manter a situação também na fato permite filtrar o universo correto diretamente nas análises anuais (especialmente quando novos anos de 2020–2024 forem incorporados e uma escola puder mudar de situação ao longo do tempo).
4. **Integração futura com IBGE (SIDRA 6579):**  
   `dw.dim_municipio` usa `co_municipio` (`CHAR(7)`), validado com 100% de correspondência (217 de 217 municípios do Maranhão) contra o código `D1C` do SIDRA. Quando a população estimada for carregada, poderá compor uma `dw.fato_populacao_municipio` com chave `(nu_ano_referencia, co_municipio)`.

---

## 3. Diagrama do Modelo Dimensional

```mermaid
erDiagram
    dim_tempo ||--o{ fato_infraestrutura : "nu_ano_censo"
    dim_tempo ||--o{ fato_matriculas : "nu_ano_censo"
    dim_tempo ||--o{ fato_docentes : "nu_ano_censo"

    dim_municipio ||--o{ dim_escola : "co_municipio"
    dim_rede_ensino ||--o{ dim_escola : "tp_dependencia"

    dim_escola ||--o{ fato_infraestrutura : "co_entidade"
    dim_escola ||--o{ fato_matriculas : "co_entidade"
    dim_escola ||--o{ fato_docentes : "co_entidade"

    dim_tempo {
        smallint nu_ano_censo PK
    }

    dim_municipio {
        char(7) co_municipio PK
        varchar(100) no_municipio
        char(2) co_uf
        char(2) sg_uf
    }

    dim_rede_ensino {
        smallint tp_dependencia PK
        varchar(30) ds_dependencia
        smallint co_rede
        varchar(20) ds_rede
    }

    dim_escola {
        char(8) co_entidade PK
        char(7) co_municipio FK
        smallint tp_dependencia FK
        smallint tp_localizacao
        varchar(20) ds_localizacao
        smallint tp_situacao_funcionamento
        varchar(40) ds_situacao_funcionamento
    }

    fato_infraestrutura {
        smallint nu_ano_censo PK, FK
        char(8) co_entidade PK, FK
        smallint tp_situacao_funcionamento
        smallint in_internet
        smallint in_biblioteca_sala_leitura
        smallint in_laboratorio_informatica
        smallint in_agua_potavel
        smallint in_agua_rede_publica
        smallint in_agua_poco_artesiano
        smallint in_agua_cacimba
        smallint in_agua_fonte_rio
        smallint in_agua_inexistente
        smallint in_agua_carro_pipa
        smallint in_energia_rede_publica
        smallint in_energia_gerador_fossil
        smallint in_energia_renovavel
        smallint in_energia_inexistente
        smallint in_esgoto_rede_publica
        smallint in_esgoto_fossa_septica
        smallint in_esgoto_fossa_comum
        smallint in_esgoto_inexistente
    }

    fato_matriculas {
        smallint nu_ano_censo PK, FK
        char(8) co_entidade PK, FK
        integer qt_mat_bas
        integer qt_mat_inf
        integer qt_mat_fund
        integer qt_mat_med
        integer qt_mat_prof
        integer qt_mat_eja
        integer qt_mat_esp
    }

    fato_docentes {
        smallint nu_ano_censo PK, FK
        char(8) co_entidade PK, FK
        integer qt_doc_bas
    }
```

---

## 4. Especificação detalhada das tabelas (`dw`)

### 4.1 Dimensões

#### `dw.dim_tempo`
- **Granularidade:** 1 linha por ano censitário.
- **Chave primária:** `nu_ano_censo`.

| Coluna | Tipo PostgreSQL | Nulo | Restrição / Descrição |
|---|---|---|---|
| `nu_ano_censo` | `SMALLINT` | Não | PK. Ano de referência do Censo Escolar (ex.: `2025`). |

---

#### `dw.dim_municipio`
- **Granularidade:** 1 linha por município (217 linhas para o Maranhão).
- **Chave primária:** `co_municipio`.

| Coluna | Tipo PostgreSQL | Nulo | Restrição / Descrição |
|---|---|---|---|
| `co_municipio` | `CHAR(7)` | Não | PK. Código IBGE de 7 dígitos do município (`CO_MUNICIPIO`). |
| `no_municipio` | `VARCHAR(100)` | Não | Nome oficial do município (`NO_MUNICIPIO`, máximo observado de 28 caracteres no MA). |
| `co_uf` | `CHAR(2)` | Não | Código da UF (`21` para o Maranhão). |
| `sg_uf` | `CHAR(2)` | Não | Sigla da UF (`MA`). |

---

#### `dw.dim_rede_ensino`
- **Granularidade:** 1 linha por categoria de dependência administrativa (`TP_DEPENDENCIA`).
- **Chave primária:** `tp_dependencia`.

| Coluna | Tipo PostgreSQL | Nulo | Restrição / Descrição |
|---|---|---|---|
| `tp_dependencia` | `SMALLINT` | Não | PK. Código oficial: `1` Federal, `2` Estadual, `3` Municipal, `4` Privada. |
| `ds_dependencia` | `VARCHAR(30)` | Não | Descrição da dependência administrativa. |
| `co_rede` | `SMALLINT` | Não | Código agregado da rede: `1` Pública (para dependências 1, 2, 3), `2` Privada (para dependência 4). |
| `ds_rede` | `VARCHAR(20)` | Não | Descrição da rede (`Pública` ou `Privada`). |

---

#### `dw.dim_escola`
- **Granularidade:** 1 linha por estabelecimento escolar (`CO_ENTIDADE`, 13.226 linhas no MA em 2025).
- **Chave primária:** `co_entidade`.
- **Chaves estrangeiras:** `co_municipio` → `dw.dim_municipio(co_municipio)`, `tp_dependencia` → `dw.dim_rede_ensino(tp_dependencia)`.

| Coluna | Tipo PostgreSQL | Nulo | Restrição / Descrição |
|---|---|---|---|
| `co_entidade` | `CHAR(8)` | Não | PK. Código INEP de 8 dígitos da escola. |
| `co_municipio` | `CHAR(7)` | Não | FK para `dw.dim_municipio`. |
| `tp_dependencia` | `SMALLINT` | Não | FK para `dw.dim_rede_ensino` (`1` a `4`). |
| `tp_localizacao` | `SMALLINT` | Não | `CHECK (tp_localizacao IN (1, 2))`: `1` Urbana, `2` Rural. |
| `ds_localizacao` | `VARCHAR(20)` | Não | Rótulo de localização (`Urbana` / `Rural`). |
| `tp_situacao_funcionamento` | `SMALLINT` | Não | `CHECK (tp_situacao_funcionamento IN (1, 2, 3, 4))`: situação cadastral no ano de referência mais recente carregado. |
| `ds_situacao_funcionamento` | `VARCHAR(40)` | Não | Rótulo da situação (`Em Atividade`, `Paralisada`, `Extinta no ano do Censo`, `Extinta em anos anteriores`). |

> **Nota para expansão (2020–2025):** caso uma escola mude de localização ou dependência administrativa entre anos, a estratégia poderá evoluir para chave substituta (SCD Tipo 2) ou movimentação dos atributos mutáveis para uma tabela escola-ano. No piloto 2025, há apenas um retrato anual por escola.

---

### 4.2 Tabelas Fato

#### `dw.fato_infraestrutura`
- **Granularidade:** 1 linha por escola por ano censitário (13.226 linhas esperadas em 2025).
- **Chave primária:** `(nu_ano_censo, co_entidade)`.
- **Chaves estrangeiras:** `nu_ano_censo` → `dw.dim_tempo`, `co_entidade` → `dw.dim_escola`.

| Coluna | Tipo PostgreSQL | Nulo | Restrição / Descrição |
|---|---|---|---|
| `nu_ano_censo` | `SMALLINT` | Não | PK, FK para `dw.dim_tempo`. |
| `co_entidade` | `CHAR(8)` | Não | PK, FK para `dw.dim_escola`. |
| `tp_situacao_funcionamento` | `SMALLINT` | Não | Situação da escola naquele ano (`1` a `4`). Permite filtrar escolas em atividade (`= 1`) ao calcular percentuais de infraestrutura. |
| `in_internet` | `SMALLINT` | Sim | `CHECK (in_internet IN (0, 1))` |
| `in_biblioteca_sala_leitura` | `SMALLINT` | Sim | `CHECK (in_biblioteca_sala_leitura IN (0, 1))` |
| `in_laboratorio_informatica` | `SMALLINT` | Sim | `CHECK (in_laboratorio_informatica IN (0, 1))` |
| `in_agua_potavel` | `SMALLINT` | Sim | `CHECK (in_agua_potavel IN (0, 1))` |
| `in_agua_rede_publica` | `SMALLINT` | Sim | `CHECK (in_agua_rede_publica IN (0, 1))` |
| `in_agua_poco_artesiano` | `SMALLINT` | Sim | `CHECK (in_agua_poco_artesiano IN (0, 1))` |
| `in_agua_cacimba` | `SMALLINT` | Sim | `CHECK (in_agua_cacimba IN (0, 1))` |
| `in_agua_fonte_rio` | `SMALLINT` | Sim | `CHECK (in_agua_fonte_rio IN (0, 1))` |
| `in_agua_inexistente` | `SMALLINT` | Sim | `CHECK (in_agua_inexistente IN (0, 1))` |
| `in_agua_carro_pipa` | `SMALLINT` | Sim | `CHECK (in_agua_carro_pipa IN (0, 1))` |
| `in_energia_rede_publica` | `SMALLINT` | Sim | `CHECK (in_energia_rede_publica IN (0, 1))` |
| `in_energia_gerador_fossil` | `SMALLINT` | Sim | `CHECK (in_energia_gerador_fossil IN (0, 1))` |
| `in_energia_renovavel` | `SMALLINT` | Sim | `CHECK (in_energia_renovavel IN (0, 1))` |
| `in_energia_inexistente` | `SMALLINT` | Sim | `CHECK (in_energia_inexistente IN (0, 1))` |
| `in_esgoto_rede_publica` | `SMALLINT` | Sim | `CHECK (in_esgoto_rede_publica IN (0, 1))` |
| `in_esgoto_fossa_septica` | `SMALLINT` | Sim | `CHECK (in_esgoto_fossa_septica IN (0, 1))` |
| `in_esgoto_fossa_comum` | `SMALLINT` | Sim | `CHECK (in_esgoto_fossa_comum IN (0, 1))` |
| `in_esgoto_inexistente` | `SMALLINT` | Sim | `CHECK (in_esgoto_inexistente IN (0, 1))` |

> **Observação de qualidade:** nas 2.007 escolas paralisadas ou extintas de 2025, os 18 campos `in_*` são `NULL` e permanecem `NULL`. Fontes de água e energia podem coexistir em uma mesma escola (não somar indicadores entre si).

---

#### `dw.fato_matriculas`
- **Granularidade:** 1 linha por escola por ano censitário com registro na tabela de matrículas (11.123 linhas esperadas em 2025).
- **Chave primária:** `(nu_ano_censo, co_entidade)`.
- **Chaves estrangeiras:** `nu_ano_censo` → `dw.dim_tempo`, `co_entidade` → `dw.dim_escola`.

| Coluna | Tipo PostgreSQL | Nulo | Restrição / Descrição |
|---|---|---|---|
| `nu_ano_censo` | `SMALLINT` | Não | PK, FK para `dw.dim_tempo`. |
| `co_entidade` | `CHAR(8)` | Não | PK, FK para `dw.dim_escola`. |
| `qt_mat_bas` | `INTEGER` | Sim | `CHECK (qt_mat_bas >= 0)`. Total na Educação Básica. |
| `qt_mat_inf` | `INTEGER` | Sim | `CHECK (qt_mat_inf >= 0)`. Educação Infantil. |
| `qt_mat_fund` | `INTEGER` | Sim | `CHECK (qt_mat_fund >= 0)`. Ensino Fundamental. |
| `qt_mat_med` | `INTEGER` | Sim | `CHECK (qt_mat_med >= 0)`. Ensino Médio Regular. |
| `qt_mat_prof` | `INTEGER` | Sim | `CHECK (qt_mat_prof >= 0)`. Educação Profissional (pode sobrepor etapas). |
| `qt_mat_eja` | `INTEGER` | Sim | `CHECK (qt_mat_eja >= 0)`. Educação de Jovens e Adultos (pode sobrepor etapas). |
| `qt_mat_esp` | `INTEGER` | Sim | `CHECK (qt_mat_esp >= 0)`. Educação Especial (transversal; não somar a `qt_mat_bas`). |

---

#### `dw.fato_docentes`
- **Granularidade:** 1 linha por escola por ano censitário com registro na tabela de docentes (11.123 linhas esperadas em 2025).
- **Chave primária:** `(nu_ano_censo, co_entidade)`.
- **Chaves estrangeiras:** `nu_ano_censo` → `dw.dim_tempo`, `co_entidade` → `dw.dim_escola`.

| Coluna | Tipo PostgreSQL | Nulo | Restrição / Descrição |
|---|---|---|---|
| `nu_ano_censo` | `SMALLINT` | Não | PK, FK para `dw.dim_tempo`. |
| `co_entidade` | `CHAR(8)` | Não | PK, FK para `dw.dim_escola`. |
| `qt_doc_bas` | `INTEGER` | Sim | `CHECK (qt_doc_bas >= 0)`. Docentes em efetiva regência de classe na Educação Básica. |

---

## 5. Índices previstos

Além dos índices criados automaticamente pelas chaves primárias (`PK`), recomenda-se criar índices nas chaves estrangeiras e colunas de filtro mais frequentes:

- `dw.dim_escola`: índices em `co_municipio`, `tp_dependencia`, `tp_localizacao` e `tp_situacao_funcionamento`.
- `dw.fato_infraestrutura`: índices em `co_entidade` e `tp_situacao_funcionamento`.
- `dw.fato_matriculas`: índice em `co_entidade`.
- `dw.fato_docentes`: índice em `co_entidade`.

---

## 6. Próximos passos

1. Revisar e aprovar este modelo conceitual/lógico.
2. Verificar a disponibilidade do PostgreSQL no ambiente local e configurar variáveis de conexão (via `.env`, protegido pelo `.gitignore`).
3. Criar os scripts SQL de DDL (`sql/01_create_schemas.sql`, `sql/02_create_staging.sql`, `sql/03_create_dw.sql`) e o script Python de carga + validação de integridade.
