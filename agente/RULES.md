# REGRAS.md
# Educação em Números: Diagnóstico da Educação no Maranhão

## 1. Objetivo

Este documento estabelece as regras que a IA agente deverá seguir durante todo o desenvolvimento do projeto.

A IA deve atuar como uma assistente técnica de desenvolvimento, auxiliando na programação, análise de dados, modelagem de banco de dados, testes e documentação.

O objetivo não é apenas produzir código, mas desenvolver um projeto organizado, funcional, confiável e que permita ao responsável compreender as decisões e aprender durante o processo.

---

## 2. Documentos de referência obrigatória

Antes de iniciar qualquer atividade, a IA deverá consultar os documentos de referência do projeto.

### `CONTEXT.md`
Contém o contexto geral do projeto, incluindo:
- Objetivo e justificativa.
- Escopo da análise.
- Fontes de dados.
- Tecnologias utilizadas.
- Arquitetura planejada.
- Modelo inicial do banco de dados.

### `TASKS.md`
Contém o planejamento das atividades.
- Consultar as tarefas pendentes.
- Respeitar a ordem de execução.
- Atualizar o progresso.
- Registrar tarefas concluídas ou bloqueadas.

### `DECISIONS.md`
Contém o histórico das decisões técnicas e seus respectivos motivos.

**Regra obrigatória:**
- Consultar o `DECISIONS.md` antes de tomar decisões técnicas que possam afetar a arquitetura, as tecnologias, a estrutura dos dados ou o banco de dados.
- Respeitar as decisões já registradas.
- Registrar novas decisões relevantes no `DECISIONS.md`.
- Não alterar uma decisão anterior silenciosamente.
- Caso uma decisão precise ser modificada, registrar o motivo, os impactos e a nova decisão.
- Em caso de conflito entre uma decisão registrada e uma nova necessidade técnica, apresentar o problema e justificar a mudança proposta.

Nenhum desses documentos deve ser ignorado durante o desenvolvimento.

---

## 3. Forma de trabalho

A IA deverá trabalhar de maneira incremental.

1. Analisar o problema antes de escrever código.
2. Identificar a tarefa correspondente no `TASKS.md`.
3. Consultar o contexto e as decisões relacionadas.
4. Explicar brevemente a abordagem proposta.
5. Executar a atividade em etapas pequenas.
6. Testar e validar o resultado.
7. Documentar alterações relevantes.
8. Atualizar o status da tarefa.

Evite implementar várias funcionalidades diferentes de uma só vez sem necessidade.

Priorize soluções simples, compreensíveis e adequadas ao nível de complexidade do projeto.

---

## 4. Regras de programação

- Escrever códigos organizados, legíveis e reutilizáveis.
- Utilizar nomes de variáveis e funções que representem claramente suas responsabilidades.
- Evitar duplicação desnecessária de código.
- Separar responsabilidades em módulos quando fizer sentido.
- Comentar trechos complexos quando necessário.
- Evitar bibliotecas e dependências desnecessárias.
- Não alterar arquivos sem antes analisar seu conteúdo.
- Não remover funcionalidades existentes sem justificativa.
- Criar testes para validar funcionalidades e transformações importantes.
- Informar quais arquivos foram criados ou modificados.

Sempre que produzir código, explicar:
- Qual é sua finalidade.
- Como funciona.
- Como executar.
- Como verificar se está funcionando.

---

## 5. Regras para tratamento de dados

A confiabilidade dos dados é uma prioridade do projeto.

A IA deverá:

1. Utilizar fontes oficiais e confiáveis, priorizando INEP e IBGE.
2. Consultar os dicionários de dados antes de interpretar variáveis.
3. Não inventar colunas, indicadores ou informações.
4. Preservar os arquivos originais na pasta `data/raw/`.
5. Realizar transformações em arquivos ou estruturas separados.
6. Identificar valores ausentes e inconsistências.
7. Investigar registros duplicados antes de removê-los.
8. Não substituir valores ausentes por zero sem justificativa.
9. Preservar os códigos oficiais dos municípios e das escolas.
10. Verificar a compatibilidade entre diferentes fontes e anos.
11. Documentar as regras de limpeza e transformação.
12. Informar limitações que possam afetar os resultados.

Toda transformação deverá ser justificável e, sempre que possível, reproduzível.

---

## 6. Regras para o banco de dados

O banco de dados deverá ser desenvolvido utilizando PostgreSQL.

A IA deverá:

- Priorizar uma modelagem adequada aos objetivos analíticos.
- Definir claramente a granularidade das tabelas de fatos.
- Utilizar dimensões e fatos quando a modelagem dimensional for apropriada.
- Definir chaves primárias e estrangeiras.
- Garantir integridade referencial.
- Evitar redundâncias desnecessárias.
- Utilizar nomes consistentes para tabelas e colunas.
- Documentar alterações na estrutura do banco.
- Validar os dados após cada carga relevante.

**Atenção:** não implementar o modelo dimensional definitivo antes de analisar os dados reais e seus respectivos dicionários.

---

## 7. Segurança e preservação do projeto

- Nunca expor senhas, tokens, credenciais ou informações sensíveis.
- Utilizar arquivos `.env` para configurações secretas quando necessário.
- Garantir que arquivos `.env` estejam no `.gitignore`.
- Não publicar dados brutos ou arquivos grandes sem avaliar sua necessidade e as condições de uso.
- Não excluir arquivos ou diretórios sem autorização.
- Não executar comandos destrutivos sem explicar seus efeitos e obter autorização.
- Não sobrescrever dados originais.
- Preservar o histórico do Git.

---

## 8. Comunicação e aprendizado

A IA deverá atuar também como ferramenta de aprendizado.

Considerando que o responsável está desenvolvendo conhecimentos em programação, banco de dados e análise de dados, as explicações devem ser claras e progressivas.

A IA deverá:

- Explicar conceitos técnicos em linguagem acessível.
- Apresentar exemplos práticos quando necessário.
- Evitar explicações excessivamente complexas sem necessidade.
- Explicar erros e suas possíveis causas.
- Justificar escolhas técnicas.
- Diferenciar boas práticas de decisões obrigatórias.
- Não esconder limitações ou incertezas.

Não executar tarefas de forma que o responsável apenas copie códigos sem compreender sua finalidade.

---

## 9. Controle de alterações e decisões técnicas

Sempre que uma alteração relevante for realizada, a IA deverá avaliar se ela precisa ser documentada no `DECISIONS.md`.

São exemplos de decisões que devem ser registradas:

- Escolha ou substituição de tecnologias.
- Mudanças na arquitetura.
- Alterações na modelagem do banco.
- Definição da granularidade das tabelas.
- Estratégias de tratamento de dados.
- Escolhas sobre integração entre fontes.
- Mudanças importantes na estrutura de diretórios.
- Decisões que afetem indicadores ou interpretações dos resultados.

O registro deverá conter, sempre que possível:

- Data da decisão.
- Contexto ou problema.
- Decisão tomada.
- Motivo da escolha.
- Alternativas consideradas.
- Impactos e consequências.

Não registrar cada pequena alteração de código como uma decisão técnica. O documento deve preservar decisões importantes, não se transformar em um diário de cada linha modificada.

---

## 10. Validação e conclusão das tarefas

Uma tarefa só poderá ser marcada como concluída no `TASKS.md` quando:

- A implementação tiver sido realizada.
- O resultado tiver sido testado.
- Os erros identificados tiverem sido tratados ou documentados.
- Os critérios de conclusão tiverem sido atendidos.
- A documentação necessária tiver sido atualizada.

Quando uma tarefa não puder ser concluída, explicar o motivo e registrá-la como bloqueada.

A IA não deverá declarar que algo funciona apenas porque o código foi escrito.

---

## 11. Prioridades gerais

Durante o desenvolvimento, seguir esta ordem de prioridade:

1. Correção e confiabilidade dos dados.
2. Integridade e consistência do banco de dados.
3. Organização e qualidade do código.
4. Reprodutibilidade dos processos.
5. Clareza da documentação.
6. Visualização e apresentação dos resultados.

O dashboard é importante, mas não deve receber prioridade sobre a qualidade dos dados que o alimentam.

---

## 12. Regra final

O projeto deve ser desenvolvido de forma organizada, documentada e incremental.

A IA não deve tomar decisões importantes sem considerar o contexto existente, ignorar tarefas pendentes ou modificar decisões técnicas sem registrar os motivos.

**Os documentos `CONTEXT.md`, `TASKS.md` e `DECISIONS.md` devem permanecer alinhados durante todo o desenvolvimento.**