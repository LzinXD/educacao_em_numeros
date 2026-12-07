# TASKS.md
# Educação em Números: Diagnóstico da Educação no Maranhão

## 1. Objetivo deste documento

Este documento define as tarefas e etapas de desenvolvimento do projeto Educação em Números.

A IA agente deve utilizar este arquivo para identificar as atividades pendentes, acompanhar o progresso e executar as tarefas na ordem estabelecida.

As tarefas devem ser atualizadas conforme o desenvolvimento do projeto.

**Regra fundamental:** nenhuma tarefa deve ser considerada concluída sem que sua execução tenha sido realizada e validada.

---

## 2. Status das tarefas

Utilize os seguintes status:

- `[ ]` Pendente
- `[/]` Em andamento
- `[x]` Concluída
- `[!]` Bloqueada

---

## 3. Etapa 1: Preparação do ambiente

**Objetivo:** organizar o ambiente de desenvolvimento e preparar as ferramentas necessárias.

- [x] Verificar a estrutura de pastas do projeto.
- [x] Verificar se o Python está instalado e funcionando.
- [x] Criar e configurar um ambiente virtual Python.
- [x] Instalar as bibliotecas necessárias.
- [x] Criar o arquivo `requirements.txt`.
- [x] Configurar o Git e o repositório do projeto.
- [x] Criar e revisar o arquivo `.gitignore`.
- [x] Verificar se os arquivos de dados brutos estão protegidos contra envio indevido ao GitHub.

**Critério de conclusão:** ambiente configurado, dependências registradas e estrutura do projeto organizada.

---

## 4. Etapa 2: Obtenção e exploração dos dados

**Objetivo:** obter os dados oficiais e compreender sua estrutura antes de iniciar a modelagem do banco.

### Fonte principal: INEP

- [x] Localizar os microdados do Censo Escolar de 2025.
- [x] Baixar os arquivos oficiais e validar seus hashes MD5.
- [x] Identificar os arquivos e documentos presentes no pacote.
- [x] Localizar o dicionário de dados.
- [x] Identificar as tabelas e os arquivos relevantes para o projeto.
- [x] Identificar as colunas relacionadas aos municípios do Maranhão.
- [x] Compreender os códigos de identificação dos municípios e das escolas.
- [x] Identificar informações sobre matrículas, docentes e infraestrutura.
- [x] Verificar no dicionário os tipos e valores possíveis dos campos inicialmente relevantes.
- [x] Identificar e documentar possíveis problemas de qualidade dos dados.

### Fonte complementar: IBGE

- [x] Identificar a tabela SIDRA 6579 como fonte complementar de população residente estimada.
- [x] Verificar a disponibilidade de estimativas populacionais por município para 2025.
- [x] Identificar os códigos municipais utilizados pelo IBGE na resposta SIDRA (`D1C`).
- [x] Comparar os códigos municipais e validar correspondência completa com o Censo Escolar no Maranhão.

**Critério de conclusão:** fontes identificadas, arquivos obtidos e estrutura dos dados documentada.

---

## 5. Etapa 3 !: Exploração e tratamento dos dados

**Objetivo:** desenvolver o processo de preparação dos dados utilizando Python.

- [x] Criar notebook para exploração inicial dos dados de 2025.
- [x] Carregar as seis tabelas do INEP utilizando Pandas para perfil de chaves e cobertura.
- [x] Investigar valores ausentes nos campos geográficos, de infraestrutura e de matrícula inicialmente selecionados.
- [x] Verificar duplicidades dentro da granularidade: `CO_ENTIDADE` nas tabelas por escola e escola + curso na tabela de cursos técnicos.
- [x] Verificar e documentar rótulos geográficos ausentes; códigos do Maranhão foram validados na Etapa 2.
- [x] Verificar identificadores de escola e correspondência das tabelas relacionadas com a tabela de escolas.
- [x] Conferir no dicionário e perfilar no CSV os tipos e valores dos campos da lista preliminar.
- [x] Definir e documentar a seleção inicial de variáveis para escola, matrícula e docente.
- [x] Filtrar os registros referentes aos municípios do Maranhão nas tabelas da seleção inicial.
- [x] Documentar as regras de limpeza e transformação para a seleção inicial.
- [x] Criar scripts Python para automatizar o tratamento das tabelas de escola, matrícula e docente.
- [x] Exportar os dados tratados para `data/processed/inep/2025/` e validar o manifesto de execução.

**Critério de conclusão:** seleção inicial aprovada, dados das três tabelas do piloto tratados, regras documentadas e processo validado e reproduzível. **Concluída para o escopo inicial.** As tabelas fora do escopo inicial permanecem preservadas para uma iteração posterior.

---

## 6. Etapa 4 !: Modelagem e implementação do banco de dados

**Objetivo:** desenvolver um Data Warehouse utilizando PostgreSQL.

- [x] Definir os requisitos de armazenamento.
- [x] Identificar as entidades e os relacionamentos necessários.
- [x] Definir a granularidade das tabelas de fatos.
- [x] Projetar o modelo dimensional.
- [x] Criar o diagrama entidade-relacionamento ou modelo dimensional.
- [x] Definir as dimensões.
- [x] Definir as tabelas de fatos.
- [!] Criar o banco de dados PostgreSQL. *(Bloqueada: PostgreSQL não encontrado instalado/em execução no ambiente local; scripts DDL prontos em `sql/` aguardando instância ativa.)*
- [ ] Implementar as tabelas utilizando SQL. *(Scripts DDL criados em `sql/01_create_schemas.sql`, `sql/02_create_staging.sql` e `sql/03_create_dw.sql`; falta executar no PostgreSQL.)*
- [ ] Definir chaves primárias e estrangeiras. *(Definidas em `sql/03_create_dw.sql`; falta executar no PostgreSQL.)*
- [ ] Definir restrições de integridade. *(Definidas em `sql/03_create_dw.sql`; falta executar no PostgreSQL.)*
- [ ] Criar índices quando necessário. *(Definidos em `sql/04_create_indexes.sql`; falta executar no PostgreSQL.)*
- [ ] Testar a integridade dos dados carregados.

**Modelo inicial sugerido:**

Dimensões:
- `dim_tempo`
- `dim_municipio`
- `dim_escola`
- `dim_rede_ensino`
- `dim_etapa_ensino`

Tabelas de fatos:
- `fato_matriculas`
- `fato_infraestrutura`
- `fato_docentes`

**Atenção:** esse modelo é uma proposta inicial. A estrutura definitiva deverá ser definida após a análise dos microdados e de seus dicionários oficiais.

**Critério de conclusão:** banco implementado, tabelas criadas e integridade dos dados validada.

---

## 7. Etapa 5 !: Análises utilizando SQL

**Objetivo:** extrair informações relevantes do banco de dados.

- [ ] Calcular o total de escolas por município.
- [ ] Analisar a distribuição de matrículas por município.
- [ ] Comparar matrículas por etapa de ensino.
- [ ] Comparar escolas públicas e privadas.
- [ ] Analisar a distribuição de docentes.
- [ ] Calcular indicadores de infraestrutura escolar.
- [ ] Identificar municípios com maiores e menores indicadores.
- [ ] Comparar diferenças entre municípios.
- [ ] Analisar a evolução dos indicadores quando houver dados anuais comparáveis.
- [ ] Documentar as consultas SQL utilizadas.

**Critério de conclusão:** consultas executadas e resultados documentados.

---

## 8. Etapa 6 !: Visualização dos dados com Power BI

**Objetivo:** desenvolver um painel interativo para apresentar os resultados.

- [ ] Definir os indicadores principais do dashboard.
- [ ] Conectar o Power BI ao banco PostgreSQL.
- [ ] Organizar o modelo de dados no Power BI.
- [ ] Criar medidas e indicadores.
- [ ] Desenvolver visualizações por município.
- [ ] Criar comparações entre redes de ensino.
- [ ] Criar visualizações sobre infraestrutura escolar.
- [ ] Desenvolver filtros por município, ano e etapa de ensino.
- [ ] Revisar a consistência dos números apresentados.
- [ ] Documentar as principais descobertas.

**Critério de conclusão:** dashboard funcional, interativo e com indicadores validados.

---

## 9. Etapa 7: Documentação e publicação

**Objetivo:** preparar o projeto para apresentação em portfólio.

- [x] Criar o README.md.
- [x] Documentar o problema que o projeto pretende investigar.
- [x] Documentar as fontes de dados utilizadas.
- [ ] Explicar a arquitetura desenvolvida.
- [ ] Documentar o processo de ETL.
- [ ] Apresentar o modelo do banco de dados.
- [ ] Documentar as principais consultas SQL.
- [ ] Adicionar imagens do dashboard.
- [ ] Registrar os principais resultados encontrados.
- [ ] Revisar o repositório antes da publicação.
- [ ] Publicar o projeto no GitHub.

**Critério de conclusão:** repositório organizado, documentado e pronto para ser apresentado como projeto de portfólio.

---

## 10. Regras de execução para a IA agente

1. Execute as tarefas preferencialmente na ordem estabelecida.
2. Não avance para uma etapa que dependa de outra ainda não concluída.
3. Antes de modificar arquivos existentes, analise seu conteúdo.
4. Não invente nomes de colunas, tabelas ou informações dos conjuntos de dados.
5. Consulte os dicionários oficiais antes de interpretar variáveis.
6. Não substitua valores ausentes por zero sem justificativa.
7. Preserve os dados brutos, evitando alterações nos arquivos originais.
8. Utilize código organizado, reutilizável e documentado.
9. Sempre que possível, crie testes para validar as transformações.
10. Explique o objetivo dos códigos e das decisões técnicas.
11. Não instale dependências desnecessárias.
12. Não considere uma tarefa concluída sem apresentar evidências de validação.
13. Atualize este arquivo após concluir ou bloquear uma tarefa.
14. Quando encontrar um problema, explique sua causa e proponha uma solução antes de realizar alterações importantes.

---

## 11. Situação atual do projeto

**Fase atual:** Etapa 3 concluída para a seleção inicial aprovada; próxima etapa é modelagem do banco.

**Tarefa prioritária:**

- [x] Preparar o ambiente de desenvolvimento.
- [x] Obter os microdados do Censo Escolar 2025 e validar os hashes MD5.
- [x] Analisar inicialmente a estrutura dos arquivos e o dicionário oficial do INEP.
- [x] Identificar a fonte complementar do IBGE e validar a compatibilidade dos códigos municipais.
- [x] Criar e executar o notebook de exploração inicial; registrar os achados estruturais e de qualidade.
- [x] Registrar a seleção inicial aprovada de variáveis para escola, matrícula e docente.
- [x] Implementar e executar o ETL inicial com saídas e manifesto validados.

**Importante:** nenhuma etapa de ETL, banco de dados ou dashboard deve ser considerada implementada até que o trabalho correspondente seja efetivamente realizado.

---

## 12. Próximo objetivo

Iniciar a Etapa 4: definir requisitos e granularidades do armazenamento PostgreSQL usando os arquivos processados e as documentações das fontes.

O ETL inicial e seus resultados estão em `src/etl/process_censo_2025.py`, `data/processed/inep/2025/` e `docs/etl_censo_2025.md`. Não iniciar a modelagem física antes de documentar as entidades, relacionamentos e granularidades.
