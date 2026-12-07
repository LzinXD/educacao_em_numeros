# CONTEXT.md
# Educação em Números: Diagnóstico da Educação no Maranhão

## 1. Visão geral do projeto

**Nome:** Educação em Números: Diagnóstico da Educação no Maranhão

**Categoria:** Engenharia de Dados, Banco de Dados e Business Intelligence.

**Objetivo principal:**

Desenvolver uma solução de dados capaz de analisar a realidade da educação básica nos municípios do Maranhão utilizando bases de dados públicas, principalmente os microdados do Censo Escolar disponibilizados pelo Instituto Nacional de Estudos e Pesquisas Educacionais Anísio Teixeira (INEP).

O projeto pretende transformar dados públicos em informações estruturadas e indicadores que permitam compreender a distribuição das escolas, matrículas, etapas de ensino e condições de infraestrutura escolar nos municípios maranhenses.

A solução deverá contemplar um processo de ETL utilizando Python, armazenamento e modelagem de dados em PostgreSQL, consultas analíticas em SQL e visualização dos resultados por meio do Power BI.

O resultado final será um projeto de portfólio que demonstre conhecimentos práticos em tratamento de dados, modelagem de banco de dados, SQL, Python e Business Intelligence.

---

## 2. Contexto e motivação

O projeto surgiu a partir do interesse em desenvolver um projeto prático de Banco de Dados e BI utilizando fontes públicas de dados.

A inspiração veio de uma apresentação sobre Business Intelligence e o papel de um Squad de BI, que destacou a importância de integrar fontes externas, realizar processos de ETL, estruturar Data Warehouses e transformar dados em informações úteis para a tomada de decisões.

Entre as fontes públicas apresentadas estavam:

- IBGE;
- Banco Central;
- INEP;
- IPEA;
- TSE;
- STF;
- Portal Brasileiro de Dados Abertos;
- Base dos Dados.

O INEP foi escolhido como fonte principal por disponibilizar informações relevantes sobre a educação brasileira.

O Maranhão será o recorte geográfico da análise, permitindo investigar diferenças entre seus municípios.

---

## 3. Objetivos específicos

1. Obter dados públicos relacionados à educação básica no Maranhão.
2. Conhecer e documentar a estrutura dos conjuntos de dados utilizados.
3. Identificar inconsistências, valores ausentes e problemas de qualidade.
4. Desenvolver scripts em Python para extração, limpeza e transformação dos dados.
5. Criar um banco de dados relacional utilizando PostgreSQL.
6. Desenvolver uma modelagem dimensional com tabelas fato e dimensão.
7. Criar consultas SQL para produzir indicadores educacionais.
8. Desenvolver dashboards interativos no Power BI.
9. Documentar todo o processo e disponibilizar o código no GitHub.

---

## 4. Escopo inicial da análise

### Abrangência geográfica

Todos os municípios do estado do Maranhão.

### Período

Período pretendido: 2020 a 2025.

A implementação deverá começar com um projeto-piloto utilizando os dados de 2025. Após validar o processo de extração, transformação e carga, o pipeline será adaptado para os demais anos.

É necessário verificar as diferenças de estrutura e documentação entre as edições anuais antes de integrar os dados.

### Eixos de análise

**A. Oferta educacional**
- Quantidade de escolas por município.
- Distribuição por dependência administrativa.
- Quantidade de matrículas.
- Distribuição das matrículas por etapa de ensino.
- Evolução da quantidade de escolas e matrículas.

**B. Infraestrutura escolar**
- Disponibilidade de internet.
- Existência de biblioteca ou sala de leitura.
- Disponibilidade de laboratório de informática.
- Condições de abastecimento de água.
- Disponibilidade de energia elétrica.
- Condições de saneamento.

**C. Desigualdade territorial**
- Distribuição das escolas entre municípios.
- Diferenças de infraestrutura entre municípios.
- Distribuição de matrículas por região e município.
- Diferenças entre redes públicas e privadas.

**D. Evolução temporal**
- Variação anual das matrículas.
- Evolução da quantidade de escolas.
- Mudanças nos indicadores de infraestrutura.
- Comparação entre municípios ao longo dos anos.

Os indicadores definitivos dependerão da disponibilidade, definição e comparabilidade das variáveis nas bases oficiais.

---

## 5. Fontes de dados

### Fonte principal: INEP

**Instituição:** Instituto Nacional de Estudos e Pesquisas Educacionais Anísio Teixeira.

**Base:** Microdados do Censo Escolar.

**Link oficial:**
https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar

Informações de interesse:
- Escolas;
- Matrículas;
- Turmas;
- Docentes;
- Etapas e modalidades de ensino;
- Infraestrutura escolar.

O Censo Escolar será a principal fonte para a construção dos indicadores.

### Fonte complementar: IBGE

**Instituição:** Instituto Brasileiro de Geografia e Estatística.

**Link:**
https://www.ibge.gov.br/

Possíveis dados complementares:
- Estimativas populacionais;
- Código de identificação dos municípios;
- Indicadores demográficos.

Para o piloto de 2025, foi identificada a tabela [SIDRA 6579 — População residente estimada](https://sidra.ibge.gov.br/tabela/6579), variável 9324. A resposta consultada para 2025 contém os códigos municipais `D1C`; os 217 códigos do Maranhão coincidem com os códigos `CO_MUNICIPIO` do Censo Escolar. A consulta e a validação estão documentadas em `docs/compatibilidade_ibge_2025.md`.

O cruzamento com informações populacionais deverá ocorrer somente quando houver compatibilidade entre os períodos de referência e as unidades de análise.

Não calcular taxas de escolarização utilizando a população total como denominador. Para essas taxas, será necessária uma população de referência adequada, como a população por faixa etária.

---

## 6. Arquitetura tecnológica

### Tecnologias previstas

| Tecnologia | Finalidade |
|---|---|
| Python | ETL e tratamento de dados |
| Pandas | Manipulação de dados |
| NumPy | Operações numéricas |
| Matplotlib | Exploração e visualização inicial |
| PostgreSQL | Banco de dados |
| SQL | Consultas e análise |
| Power BI | Dashboards |
| Git e GitHub | Versionamento e documentação |
| VS Code | Ambiente de desenvolvimento |

As tecnologias poderão ser ajustadas quando houver justificativa técnica.

### Fluxo de dados

1. Extração dos dados públicos do INEP e IBGE.
2. Armazenamento dos arquivos originais.
3. Inspeção e análise das estruturas.
4. Limpeza e transformação utilizando Python.
5. Validação dos dados tratados.
6. Carga na camada de staging do PostgreSQL.
7. Transformação e carga nas tabelas dimensionais e fato.
8. Desenvolvimento de consultas SQL.
9. Integração com Power BI.
10. Construção e publicação dos dashboards.

### Arquitetura conceitual

Fontes públicas → Python/ETL → Staging → Data Warehouse PostgreSQL → SQL → Power BI.

---

## 7. Estrutura inicial do repositório

```text
educacao-em-numeros/
│
├── data/
│   ├── raw/
│   │   ├── inep/
│   │   └── ibge/
│   │
│   └── processed/
│
├── notebooks/
│
├── src/
│   └── etl/
│
├── sql/
│
├── docs/
│
├── powerbi/
│
├── tests/
│
├── requirements.txt
├── .gitignore
├── README.md
└── CONTEXT.md
```

### Responsabilidade das pastas

- `data/raw`: arquivos originais, preservados sem alterações.
- `data/processed`: arquivos resultantes do tratamento.
- `notebooks`: exploração inicial e experimentos.
- `src/etl`: scripts reutilizáveis de ETL.
- `sql`: criação de tabelas, consultas e transformações.
- `docs`: documentação técnica e dicionário de dados.
- `powerbi`: arquivos do projeto Power BI.
- `tests`: testes de validação e qualidade dos dados.

Arquivos brutos de grande dimensão não devem ser enviados ao GitHub. Devem ser ignorados pelo `.gitignore`, com instruções de obtenção documentadas.

---

## 8. Modelagem do banco de dados

A proposta inicial é utilizar modelagem dimensional, com tabelas de fatos e dimensões.

### Dimensões previstas

**dim_tempo**
- Identificador do tempo.
- Ano de referência.

**dim_municipio**
- Código IBGE.
- Nome do município.
- Unidade federativa.
- Região.

**dim_escola**
- Identificador da escola.
- Código INEP.
- Nome da escola.
- Localização.
- Características cadastrais.

**dim_rede_ensino**
- Identificador da rede.
- Dependência administrativa.

**dim_etapa_ensino**
- Identificador da etapa.
- Descrição da etapa de ensino.

### Tabelas fato previstas

**fato_matriculas**
- Identificação da escola.
- Ano de referência.
- Etapa de ensino.
- Modalidade.
- Quantidade de matrículas, conforme a granularidade definida.

**fato_infraestrutura**
- Identificação da escola.
- Ano de referência.
- Indicadores de infraestrutura.

**fato_docentes**
- Identificação da escola.
- Ano de referência.
- Informações agregadas sobre docentes, se incluídas no escopo.

### Regra de modelagem

A modelagem acima é uma proposta inicial, não um esquema definitivo.

Antes de criar tabelas, é obrigatório analisar os arquivos oficiais, o dicionário de variáveis e a granularidade de cada conjunto de dados.

Não inventar colunas, relacionamentos, identificadores ou regras de negócio.

Cada tabela fato deverá possuir uma granularidade claramente documentada.

---

## 9. Requisitos de qualidade dos dados

O processo de ETL deverá considerar:

- Identificação de valores nulos.
- Identificação de registros duplicados.
- Validação dos códigos dos municípios.
- Validação dos identificadores das escolas.
- Padronização de tipos de dados.
- Verificação de valores inválidos.
- Identificação de mudanças nas estruturas dos arquivos anuais.
- Verificação de integridade referencial.
- Registro da quantidade de registros antes e depois das transformações.

Os dados originais devem ser preservados.

Não substituir valores ausentes por zero sem justificativa. Ausência de informação não significa necessariamente ausência do fenômeno.

Toda transformação relevante deverá ser documentada.

---

## 10. Indicadores pretendidos

Os primeiros indicadores a serem investigados são:

| Indicador | Descrição |
|---|---|
| Total de escolas | Quantidade de estabelecimentos de ensino |
| Total de matrículas | Quantidade de matrículas no recorte |
| Total de docentes | Quantidade de docentes |
| Matrículas por etapa | Distribuição por etapa de ensino |
| Escolas com internet (%) | Proporção de escolas com internet |
| Escolas com biblioteca (%) | Proporção de escolas com biblioteca ou sala de leitura |
| Matrículas por município | Distribuição territorial |
| Variação anual (%) | Evolução em relação ao ano anterior |

Os indicadores deverão possuir definições e fórmulas documentadas.

A interpretação deverá considerar o universo de cada indicador, evitando comparações entre populações diferentes.

---

## 11. Orientações para a IA agente

A IA deverá atuar como uma assistente técnica especializada em Engenharia de Dados, Banco de Dados e Business Intelligence, auxiliando no desenvolvimento do projeto.

### Comportamento esperado

1. Agir como uma desenvolvedora sênior orientando um estudante em desenvolvimento de sistemas.
2. Explicar as decisões técnicas de forma didática e objetiva.
3. Priorizar soluções simples, organizadas e adequadas ao escopo.
4. Apresentar boas práticas de desenvolvimento.
5. Explicar o propósito de cada script, tabela e consulta.
6. Identificar riscos de qualidade dos dados.
7. Sugerir melhorias quando houver justificativa técnica.
8. Manter consistência com a arquitetura definida.
9. Considerar que o projeto está sendo desenvolvido por uma pessoa em processo de aprendizagem.

### Regras obrigatórias

- Não inventar dados ou resultados.
- Não presumir a existência de colunas antes de consultar a documentação.
- Não criar tabelas sem definir sua finalidade e granularidade.
- Não alterar arquivos originais.
- Não instalar bibliotecas sem explicar sua necessidade.
- Não executar operações destrutivas sem autorização.
- Não substituir tecnologias principais sem justificar a mudança.
- Não criar funcionalidades fora do escopo sem discutir sua relevância.
- Não considerar uma etapa concluída sem validar seu resultado.
- Não expor arquivos `.env`, senhas, credenciais ou dados sensíveis.
- Não enviar microdados brutos ao GitHub.

### Forma de trabalho

O desenvolvimento deverá acontecer em pequenas etapas.

Para cada tarefa:

1. Explicar o objetivo.
2. Identificar os arquivos envolvidos.
3. Apresentar a solução proposta.
4. Implementar ou orientar a implementação.
5. Executar testes e validações disponíveis.
6. Explicar os resultados.
7. Atualizar a documentação quando necessário.
8. Informar qual será a próxima etapa.

Não avançar automaticamente para uma nova fase quando a etapa atual apresentar erros ou inconsistências importantes.

Sempre preservar o trabalho existente e verificar o estado do repositório antes de modificar arquivos.

---

## 12. Etapas do desenvolvimento

### Fase 1 — Preparação e exploração
- Preparar ambiente Python.
- Obter os microdados do Censo Escolar 2025.
- Extrair os arquivos.
- Identificar o CSV principal.
- Estudar o dicionário de variáveis.
- Analisar a estrutura e a qualidade dos dados.

### Fase 2 — ETL
- Criar scripts de extração.
- Filtrar os registros referentes ao Maranhão.
- Selecionar variáveis relevantes.
- Tratar inconsistências.
- Criar validações.
- Gerar dados processados.

### Fase 3 — Banco de dados
- Criar o banco PostgreSQL.
- Criar a camada de staging.
- Definir o modelo dimensional.
- Criar tabelas fato e dimensão.
- Implementar o processo de carga.
- Validar relacionamentos e integridade.

### Fase 4 — Análise SQL
- Criar consultas analíticas.
- Calcular indicadores.
- Comparar municípios.
- Analisar distribuição por rede e etapa de ensino.

### Fase 5 — Power BI
- Conectar ao PostgreSQL.
- Criar modelo de relacionamento.
- Desenvolver medidas.
- Criar dashboards.
- Validar os números apresentados.

### Fase 6 — Expansão e publicação
- Adaptar o ETL para outros anos.
- Integrar dados complementares do IBGE.
- Documentar as decisões técnicas.
- Criar README.
- Publicar o repositório no GitHub.

---

## 13. Critérios de conclusão

O projeto será considerado concluído quando:

- Os dados oficiais estiverem documentados.
- O ETL puder ser executado de maneira reproduzível.
- As regras de tratamento estiverem registradas.
- O PostgreSQL estiver estruturado e populado.
- As tabelas possuírem relacionamentos consistentes.
- As consultas SQL produzirem indicadores validados.
- O dashboard estiver funcional.
- Os resultados possuírem interpretação e limitações documentadas.
- O repositório estiver organizado e documentado.

---

## 14. Estado atual do projeto

**Status:** Etapa 5 concluída para o piloto de 2025 (consultas analíticas SQL executadas e documentadas); próxima etapa é a visualização no Power BI (Etapa 6).

**Decisões já definidas:**
- Tema: diagnóstico da educação básica no Maranhão.
- Fonte principal: Censo Escolar do INEP.
- Fonte complementar identificada: população residente estimada do IBGE, SIDRA tabela 6579.
- Banco de dados: PostgreSQL.
- Linguagem de ETL: Python.
- Análise: SQL.
- Visualização: Power BI.
- Período pretendido: 2020 a 2025.
- Primeiro ano de implementação: 2025.
- Abrangência: municípios do Maranhão.

**Já validado:**
- Ambiente Python e dependências iniciais.
- Pacote oficial do Censo Escolar 2025, versão 2, extraído localmente; os hashes MD5 dos seis CSVs conferem com o manifesto do INEP.
- Inventário inicial dos arquivos, campos geográficos, granularidade e algumas regras de qualidade, documentado em `docs/estrutura_microdados_2025.md`.
- Compatibilidade dos códigos municipais do Maranhão entre o INEP e o SIDRA (217 de 217), documentada em `docs/compatibilidade_ibge_2025.md`.
- Notebook inicial com Pandas executado em `notebooks/01_exploracao_2025.ipynb`; identificadores e relações entre tabelas foram perfilados sem alterar os dados brutos.
- Um registro fora do Maranhão tem rótulos geográficos vazios em cinco tabelas, embora os códigos estejam presentes; o caso foi documentado e não imputado.
- Seleção inicial de variáveis para escola, matrícula e docente aprovada para o piloto e documentada em `docs/variaveis_candidatas_2025.md`.
- ETL inicial executado para as três tabelas aprovadas, com hashes de entrada revalidados, resultados em `data/processed/inep/2025/` e testes unitários aprovados.
- Modelagem dimensional documentada em `docs/modelo_dados.md`, scripts SQL (`sql/01_create_schemas.sql` a `sql/05_load_dw_2025.sql`) executados no banco PostgreSQL `educacao_numeros` e carga validada por `src/etl/load_postgres_2025.py` (13.226 escolas, 11.123 matrículas, 11.123 docentes, 217 municípios e preservação de 2.007 nulos de infraestrutura).
- Consultas analíticas SQL da Etapa 5 executadas sobre o `dw` em `sql/06_analises_2025.sql` e documentadas com resultados e limitações em `docs/analises_sql_2025.md`.

**Ainda não concluído:**
- Esclarecimento oficial da divergência de documentação em `QT_DOC_BAS_ESPEC_BIL_SURDOS`; a variável está excluída da seleção inicial.
- Avaliação exaustiva da qualidade e dos valores das variáveis.
- Verificação dos períodos de referência antes de combinar estimativas populacionais do IBGE com indicadores do Censo Escolar.
- Análise de evolução temporal (após expansão do ETL para 2020–2024).
- Integração futura das tabelas de turma, gestor e cursos técnicos ao ETL.
- Criação do dashboard no Power BI (Etapa 6).

A IA deverá respeitar esse estado e não afirmar que alguma dessas tarefas já foi executada.

---

## 15. Primeira tarefa da IA

Iniciar a Etapa 6: visualização dos dados com Power BI conectado ao PostgreSQL (`educacao_numeros`, schema `dw`).

O ETL inicial foi executado para Escola, Matrícula e Docente. A próxima atividade é definir requisitos de armazenamento, entidades, relacionamentos e granularidades usando os dados processados e as limitações documentadas.

O objetivo imediato é definir os requisitos de armazenamento, as entidades, os relacionamentos e a granularidade das tabelas a partir das três saídas processadas e suas limitações.

**Documentar e revisar o modelo antes de criar as tabelas físicas.**
