# Seleção inicial de variáveis — Censo Escolar 2025

**Status:** seleção inicial aprovada para a primeira versão do ETL. Revisões futuras exigem justificativa e documentação.  
**Base das definições:** dicionário oficial do Censo Escolar da Educação Básica 2025, versão 2.

## Regras de seleção

- Considerar variáveis presentes no CSV e descritas como coletadas em 2025 no dicionário.
- Preservar os identificadores como texto, embora o dicionário os classifique como numéricos.
- Manter os vazios distintos de zero.
- Não somar medidas de etapas com medidas transversais/modalidades sem confirmar se são mutuamente exclusivas.
- Manter a situação de funcionamento da escola para tornar explícito o universo dos indicadores.

## Escola: identificação e recortes

| Variáveis | Uso previsto |
|---|---|
| `NU_ANO_CENSO` | Ano de referência. |
| `SG_UF`, `CO_UF`, `CO_MUNICIPIO`, `NO_MUNICIPIO` | Recorte estadual e agrupamento municipal. No Maranhão, validar `SG_UF = MA` com `CO_UF = 21`. |
| `CO_ENTIDADE` | Identificador da escola e chave das tabelas agregadas. |
| `CO_REDE`, `TP_DEPENDENCIA` | `CO_REDE` separa Pública/Privada; `TP_DEPENDENCIA` detalha Federal/Estadual/Municipal/Privada. `CO_REDE` é derivada de `TP_DEPENDENCIA`, portanto as duas não são medidas independentes. |
| `TP_LOCALIZACAO` | Comparação entre localização urbana e rural. |
| `TP_SITUACAO_FUNCIONAMENTO` | Distinguir escola em atividade, paralisada e extinta. |

`NO_ENTIDADE` fica fora da primeira lista para agregações municipais; pode ser incluída depois se houver necessidade de apresentar detalhes por escola.

Categorias oficiais usadas para interpretar os recortes: `CO_REDE` (`1` Pública, `2` Privada), `TP_DEPENDENCIA` (`1` Federal, `2` Estadual, `3` Municipal, `4` Privada), `TP_LOCALIZACAO` (`1` Urbana, `2` Rural) e `TP_SITUACAO_FUNCIONAMENTO` (`1` Em Atividade, `2` Paralisada, `3` Extinta no ano do Censo, `4` Extinta em anos anteriores). No MA foram observados os códigos `1`–`3` para situação de funcionamento.

## Escola: infraestrutura

O dicionário define `0 - Não` e `1 - Sim` para os campos binários abaixo. Nas escolas MA em atividade, os 18 campos foram observados sem vazios e somente com os valores `0`/`1`.

| Tema | Variáveis candidatas |
|---|---|
| Internet | `IN_INTERNET` |
| Biblioteca/sala de leitura | `IN_BIBLIOTECA_SALA_LEITURA` |
| Laboratório de informática | `IN_LABORATORIO_INFORMATICA` |
| Água | `IN_AGUA_POTAVEL`, `IN_AGUA_REDE_PUBLICA`, `IN_AGUA_POCO_ARTESIANO`, `IN_AGUA_CACIMBA`, `IN_AGUA_FONTE_RIO`, `IN_AGUA_INEXISTENTE`, `IN_AGUA_CARRO_PIPA` |
| Energia | `IN_ENERGIA_REDE_PUBLICA`, `IN_ENERGIA_GERADOR_FOSSIL`, `IN_ENERGIA_RENOVAVEL`, `IN_ENERGIA_INEXISTENTE` |
| Esgotamento sanitário | `IN_ESGOTO_REDE_PUBLICA`, `IN_ESGOTO_FOSSA_SEPTICA`, `IN_ESGOTO_FOSSA_COMUM`, `IN_ESGOTO_INEXISTENTE` |

Não foram selecionadas `IN_AGUA_FILTRADA`, `IN_ENERGIA_GERADOR` e `IN_ENERGIA_OUTROS`: o dicionário indica que não foram coletadas em 2025 e elas não constam no CSV. `IN_ESGOTO_FOSSA` também fica fora da seleção detalhada porque o dicionário a descreve como derivada de `IN_ESGOTO_FOSSA_SEPTICA` e `IN_ESGOTO_FOSSA_COMUM`. Fontes de água e energia podem coexistir; não somar seus indicadores binários.

Para os campos de infraestrutura, os vazios observados correspondem às escolas paralisadas/extintas. A regra para o universo de cada indicador ainda deve ser decidida e documentada; não substituir esses vazios por zero.

## Matrícula

| Variável | Definição resumida no dicionário |
|---|---|
| `QT_MAT_BAS` | Matrículas da Educação Básica, com exclusões descritas pelo INEP para turmas exclusivas de atividade complementar e AEE. |
| `QT_MAT_INF` | Matrículas da Educação Infantil. |
| `QT_MAT_FUND` | Matrículas do Ensino Fundamental. |
| `QT_MAT_MED` | Matrículas do Ensino Médio Regular. |
| `QT_MAT_PROF` | Matrículas da Educação Profissional, incluindo modalidades e etapas especificadas no dicionário. |
| `QT_MAT_EJA` | Matrículas da Educação de Jovens e Adultos. |
| `QT_MAT_ESP` | Matrículas de estudantes com deficiência, TEA ou altas habilidades/superdotação. |

As sete variáveis estão no CSV, o dicionário as marca como disponíveis em 2025 e, no recorte MA, não foram observados valores vazios ou não numéricos. `QT_MAT_PROF`, `QT_MAT_EJA` e `QT_MAT_ESP` são recortes/modos que podem se sobrepor a etapas; não somá-los automaticamente entre si ou a `QT_MAT_BAS`. Os valores são contagens de matrículas, não necessariamente de estudantes únicos.

## Docentes

- `QT_DOC_BAS`: contagem por escola de docentes em efetiva regência de classe, conforme a definição e as modalidades de atuação descritas pelo INEP. É a medida total preliminar para o piloto; não equivale ao conjunto de todos os funcionários da escola.
- `QT_DOC_BAS_ESPEC_BIL_SURDOS`: **excluída da seleção inicial**. O dicionário marca não coleta em 2025, mas a coluna consta no CSV e contém valores positivos em 5.422 registros nacionais (315 no MA). A documentação deve ser reconciliada antes de qualquer uso.

`QT_DOC_BAS` está no CSV, é marcado como coletado em 2025 no dicionário e não apresentou vazios ou valores não numéricos nos registros MA.

## Granularidade, ausências e próximos passos

- Escola, matrícula e docente têm uma linha por escola na versão analisada e se relacionam por `CO_ENTIDADE`.
- 96 escolas MA em atividade não têm linha nas tabelas de matrícula, docente ou turma; todas têm linha na tabela de gestor. Nas linhas existentes da tabela de matrícula, `QT_MAT_BAS` não tem vazios e os valores observados no MA são positivos. A ausência de linha nas outras tabelas não será imputada como zero sem confirmação da regra oficial.
- A tabela de cursos técnicos fica fora desta primeira lista: possui várias linhas por escola e sua granularidade escola + curso exige tratamento separado.
- A lista é uma proposta para análise inicial, não uma fórmula de indicadores nem uma decisão final de modelagem. Antes do ETL, falta revisar a lista, definir o universo de cada indicador e esclarecer o tratamento das ausências sem documentação suficiente.
