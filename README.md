# Educação em Números: Diagnóstico da Educação no Maranhão

Projeto de Engenharia de Dados e Business Intelligence para explorar a oferta e as condições da educação básica nos municípios do Maranhão, utilizando principalmente os microdados oficiais do Censo Escolar, disponibilizados pelo INEP.

## Objetivo do projeto

O projeto busca construir um diagnóstico descritivo da educação básica nos municípios do Maranhão a partir de dados públicos oficiais. A ideia é transformar microdados do Censo Escolar em informações organizadas e indicadores que ajudem a observar como a oferta educacional e as condições de infraestrutura se distribuem pelo território e entre as redes de ensino.

O trabalho começa com um piloto usando os microdados de 2025. Primeiro, será necessário compreender os arquivos, a granularidade e as definições do dicionário oficial. Só então serão selecionadas as variáveis e estabelecidas as regras de tratamento e cálculo. Essa sequência evita interpretar campos sem respaldo na documentação ou comparar medidas que representem universos diferentes.

### O que o projeto pretende investigar

- Como escolas e matrículas estão distribuídas entre os municípios maranhenses?
- Como as matrículas se distribuem entre etapas e modalidades de ensino, conforme os dados disponíveis?
- Quais diferenças aparecem entre redes públicas e privadas na oferta educacional?
- Como se distribuem condições de infraestrutura escolar, como acesso à internet, biblioteca ou sala de leitura, laboratórios, água, energia e saneamento, quando essas variáveis estiverem disponíveis e forem comparáveis?
- Como esses indicadores se alteram ao longo dos anos, após validar a comparabilidade das edições do Censo Escolar?

As perguntas são orientadoras, não resultados antecipados. O conjunto final de indicadores dependerá do conteúdo dos arquivos e das definições oficiais do INEP.

### Objetivos específicos

1. Obter e documentar os microdados oficiais e seus dicionários.
2. Investigar a estrutura, os tipos, os valores ausentes e possíveis inconsistências dos arquivos.
3. Desenvolver um processo reproduzível de preparação e validação dos dados com Python.
4. Modelar e armazenar os dados em PostgreSQL, definindo a granularidade das tabelas antes da implementação.
5. Criar consultas SQL para calcular indicadores educacionais por município, rede e etapa de ensino, conforme a disponibilidade dos campos.
6. Apresentar os resultados em um dashboard no Power BI, com definições e limitações documentadas.

### Resultado esperado

Ao final, espera-se ter um fluxo documentado da fonte ao indicador — extração, preparação, validação, armazenamento, análise e visualização — que possa ser reproduzido e futuramente adaptado a outros anos. O projeto é descritivo: seus indicadores permitirão caracterizar distribuições e diferenças observadas, sem por si só demonstrar causas ou efeitos.

Taxas que utilizem população como denominador só serão consideradas com uma população de referência adequada, compatível com a faixa etária, o período e a unidade geográfica. A população total, isoladamente, não será usada para calcular taxas de escolarização.

## Escopo

- **Abrangência geográfica:** municípios do Maranhão.
- **Período pretendido:** 2020 a 2025.
- **Ano-piloto atual:** 2025.
- **Fonte principal:** Censo Escolar do INEP.
- **Fonte complementar identificada:** população residente estimada do IBGE, SIDRA tabela 6579, variável 9324, ano 2025.

A escolha de 2025 como piloto está registrada em [`agente/DECISIONS.md`](agente/DECISIONS.md). A integração com outros anos dependerá da análise das diferenças entre arquivos e dicionários anuais.

## Tecnologias previstas

| Tecnologia | Uso |
|---|---|
| Python | Exploração e ETL |
| Pandas e NumPy | Manipulação e análise dos dados |
| Matplotlib | Exploração visual inicial |
| PostgreSQL e SQL | Armazenamento e consultas analíticas |
| Power BI | Dashboard |
| Git | Versionamento |

## Arquitetura desenvolvida

```text
Microdados INEP (data/raw/)
        │
        ▼  Python + Pandas (src/etl/process_censo_2025.py)
CSVs tratados do Maranhão (data/processed/inep/2025/)
        │
        ▼  Python + psycopg COPY (src/etl/load_postgres_2025.py)
PostgreSQL: schema staging ──▶ schema dw (Star Schema)
        │
        ├──▶ Consultas Analíticas SQL (sql/06_analises_2025.sql)
        └──▶ Power BI Desktop (docs/guia_powerbi_2025.md)
```

## Estado atual

O piloto de **2025** está com as etapas de preparação, exploração, ETL, Data Warehouse PostgreSQL e análises SQL concluídas e validadas:

- **Exploração e ETL:** pacote oficial V2 validado por MD5, seleção aprovada para Escola, Matrícula e Docente e exportação tratada em `data/processed/inep/2025/`.
- **Data Warehouse (`educacao_numeros`):** modelagem dimensional implementada em PostgreSQL (`staging` + `dw`), carregada e validada com **13.226** escolas, **11.123** registros de matrícula, **11.123** de docentes e **217** municípios, preservando os **2.007** nulos de infraestrutura das escolas paralisadas/extintas.
- **Análises SQL:** consultas executadas e documentadas em [`docs/analises_sql_2025.md`](docs/analises_sql_2025.md).
- **Power BI:** guia de conexão, modelo estrela, medidas DAX e checklist de validação prontos em [`docs/guia_powerbi_2025.md`](docs/guia_powerbi_2025.md) (aguardando montagem do `.pbix` e capturas de tela).

A fonte do IBGE foi verificada: os 217 códigos municipais retornados pela consulta SIDRA para 2025 coincidem com os 217 códigos do Maranhão no INEP. A população total fica restrita à contextualização; não será usada como denominador para taxas de escolarização. Detalhes e limitações em [`docs/compatibilidade_ibge_2025.md`](docs/compatibilidade_ibge_2025.md).

O download oficial deve ser salvo em `data/raw/inep/`. Os arquivos dessa pasta são ignorados pelo Git; os dados brutos devem permanecer locais e sem alterações.

## Configurar o ambiente

Os comandos abaixo são para Windows PowerShell, a partir da pasta raiz do projeto:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

Para validar as bibliotecas instaladas:

```powershell
.\.venv\Scripts\python.exe -c "import pandas, numpy, matplotlib; print(pandas.__version__, numpy.__version__, matplotlib.__version__)"
```

Dependências testadas no ambiente Python 3.14: `pandas` 3.1.2, `numpy` 2.5.5, `matplotlib` 3.11.2, `openpyxl` 3.1.5, `psycopg[binary]` 3.3.9 e `python-dotenv` 1.2.4. Os intervalos de versões estão definidos em `requirements.txt`.

Para conectar ao PostgreSQL, crie um arquivo `.env` na raiz a partir do modelo [`.env.example`](.env.example) com as credenciais da sua instância local (o `.env` é ignorado pelo Git).

## Exploração inicial

O notebook [`notebooks/01_exploracao_2025.ipynb`](notebooks/01_exploracao_2025.ipynb) perfila chaves, ausências e variáveis selecionadas nas tabelas de escola, matrícula e docente. Para executá-lo no VS Code, abra-o a partir da pasta do projeto e selecione o interpretador Python de `.venv`. Ele lê arquivos em `data/raw/` sem alterá-los; campos vazios e escolas sem linha de matrícula são mantidos como situações distintas de zero.

A seleção inicial aprovada está em [`docs/variaveis_candidatas_2025.md`](docs/variaveis_candidatas_2025.md); eventuais mudanças nos campos devem ser justificadas e registradas.

## ETL inicial

O ETL está em [`src/etl/process_censo_2025.py`](src/etl/process_censo_2025.py). Ele valida os hashes MD5 das fontes selecionadas, filtra o Maranhão, preserva códigos como texto, mantém ausências sem imputação e grava as tabelas separadamente em `data/processed/inep/2025/`. O manifesto contém contagens e verificações da execução.

```powershell
.\.venv\Scripts\python.exe src/etl/process_censo_2025.py
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

As regras, saídas e limitações estão em [`docs/etl_censo_2025.md`](docs/etl_censo_2025.md). Para substituir saídas já existentes, execute o ETL com `--overwrite`.

## Data Warehouse (PostgreSQL)

A modelagem dimensional está documentada em [`docs/modelo_dados.md`](docs/modelo_dados.md) e organizada em dois schemas:

- `staging`: espelha os CSVs processados (`escolas_ma_2025`, `matriculas_ma_2025`, `docentes_ma_2025`).
- `dw`: modelo estrela com 4 dimensões (`dim_tempo`, `dim_municipio`, `dim_rede_ensino`, `dim_escola`) e 3 tabelas fato na granularidade `(nu_ano_censo, co_entidade)` (`fato_infraestrutura`, `fato_matriculas`, `fato_docentes`).

Para criar as tabelas, carregar os dados via `COPY`, transformar `staging -> dw` e validar as contagens:

```powershell
.\.venv\Scripts\python.exe src/etl/load_postgres_2025.py
```

Os scripts SQL correspondentes estão em [`sql/01_create_schemas.sql`](sql/01_create_schemas.sql) a [`sql/05_load_dw_2025.sql`](sql/05_load_dw_2025.sql).

## Análises SQL e principais resultados (2025)

As consultas analíticas estão em [`sql/06_analises_2025.sql`](sql/06_analises_2025.sql) e os resultados consolidados em [`docs/analises_sql_2025.md`](docs/analises_sql_2025.md). Principais números observados no Maranhão em 2025:

- **Escolas cadastradas:** `13.226` (`11.219` em atividade, `1.847` paralisadas e `160` extintas no ano do Censo).
- **Redes de ensino (escolas ativas):** a rede municipal concentra `8.989` escolas (`80,12%`), `1.259.991` matrículas e `94.010` docentes. Total estadual: `1.821.863` matrículas na Educação Básica e `130.782` docentes.
- **Infraestrutura (`11.219` escolas ativas):** `86,11%` possuem acesso à internet, `91,22%` água potável, `29,94%` biblioteca/sala de leitura, `9,77%` laboratório de informática e `7,51%` não possuem esgotamento sanitário.
- **Desigualdade urbana × rural:** internet (`97,62%` urbana vs. `79,25%` rural), biblioteca/sala de leitura (`54,85%` vs. `15,07%`) e ausência de esgoto (`1,72%` vs. `10,96%`).

## Dashboard (Power BI)

O roteiro de conexão ao PostgreSQL, relacionamentos do modelo estrela, medidas DAX e checklist de validação numérica está em [`docs/guia_powerbi_2025.md`](docs/guia_powerbi_2025.md). Os arquivos do painel e capturas de tela serão adicionados na pasta `powerbi/`.

## Obter os microdados

1. Acesse a [página oficial de Microdados do Censo Escolar do INEP](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar).
2. Baixe o pacote referente ao ano de 2025: [Microdados do Censo Escolar 2025 (ZIP)](https://download.inep.gov.br/dados_abertos/microdados_censo_escolar_2025_.zip).
3. Salve o arquivo original em `data/raw/inep/`.
4. Antes de interpretar variáveis ou definir tabelas, consulte os arquivos de documentação e o dicionário incluídos no pacote.

O pacote pode ser grande. Não o envie ao GitHub nem altere o arquivo original. Os dados tratados deverão ser armazenados separadamente em `data/processed/`.

## Estrutura do repositório

```text
.
├── agente/             # Contexto, regras, tarefas e decisões do projeto
├── data/
│   ├── raw/            # Dados originais, não versionados
│   └── processed/      # Saídas futuras do tratamento
├── docs/               # Documentação técnica e levantamentos
├── notebooks/          # Exploração de dados
├── powerbi/            # Arquivos futuros do dashboard
├── sql/                # Consultas e scripts SQL
├── src/etl/            # Código reutilizável de ETL
├── tests/              # Testes de validação
├── requirements.txt
└── README.md
```

## Princípios de análise

- Consultar fontes e dicionários oficiais antes de interpretar campos.
- Preservar os arquivos originais e documentar transformações.
- Investigar valores ausentes e duplicados antes de tratá-los.
- Não substituir valores ausentes por zero sem justificativa.
- Definir a granularidade antes de modelar fatos ou calcular indicadores.
- Não afirmar resultados antes de executar e validar as análises.

## Documentos do projeto

- [`agente/CONTEXT.md`](agente/CONTEXT.md): escopo e arquitetura planejada.
- [`agente/TASKS.md`](agente/TASKS.md): tarefas e situação atual.
- [`agente/RULES.md`](agente/RULES.md): regras de desenvolvimento.
- [`agente/DECISIONS.md`](agente/DECISIONS.md): histórico de decisões técnicas.
- [`docs/levantamento_inicial.md`](docs/levantamento_inicial.md): levantamento inicial do ambiente e da fonte de dados.
- [`docs/estrutura_microdados_2025.md`](docs/estrutura_microdados_2025.md): estrutura, granularidade, integridade e alertas da primeira inspeção do pacote 2025.
- [`docs/compatibilidade_ibge_2025.md`](docs/compatibilidade_ibge_2025.md): consulta da população estimada do IBGE e validação dos códigos municipais.
- [`docs/variaveis_candidatas_2025.md`](docs/variaveis_candidatas_2025.md): seleção inicial aprovada para escola, matrícula e docente.
- [`docs/etl_censo_2025.md`](docs/etl_censo_2025.md): regras, saídas e validações do ETL inicial.
- [`docs/modelo_dados.md`](docs/modelo_dados.md): especificação do modelo dimensional e diagrama ER do Data Warehouse.
- [`docs/analises_sql_2025.md`](docs/analises_sql_2025.md): resultados das consultas SQL e regras de interpretação.
- [`docs/guia_powerbi_2025.md`](docs/guia_powerbi_2025.md): guia de conexão, medidas DAX e validação para o Power BI.
- [`src/etl/process_censo_2025.py`](src/etl/process_censo_2025.py): execução reproduzível do ETL inicial.
- [`src/etl/load_postgres_2025.py`](src/etl/load_postgres_2025.py): carga `staging -> dw` e validação no PostgreSQL.
- [`sql/`](sql/): scripts DDL, carga e consultas analíticas.
- [`notebooks/01_exploracao_2025.ipynb`](notebooks/01_exploracao_2025.ipynb): perfil inicial das tabelas de escola, matrícula e docente.

## Licença e uso dos dados

Os dados são disponibilizados pelo INEP. Consulte as condições de uso e a documentação na fonte oficial antes de redistribuir qualquer arquivo. Este repositório não versiona microdados brutos.
