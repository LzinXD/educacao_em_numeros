# Estrutura dos microdados do Censo Escolar 2025

## Fonte e documentação

- Fonte: [página oficial de microdados do Censo Escolar do INEP](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar).
- Pacote local: `data/raw/inep/microdados_censo_escolar_2025_v2/`.
- Versão: V2. O manual do usuário informa julho de 2026.
- Manual: `leia-me/Leia-me_v2.pdf`.
- Dicionário: `Anexos/ANEXO I - Dicionário de Dados/dicionário_dados_educação_básica.xlsx`.
- Os CSVs são delimitados por ponto e vírgula (`;`), segundo o manual.
- UTF-8 apresentou `UnicodeDecodeError` na leitura do cabeçalho; Windows-1252 (`cp1252`) permitiu ler os seis CSVs na inspeção inicial. A codificação deve permanecer explícita no processo de leitura.

## Integridade dos arquivos

Os seis hashes calculados localmente coincidiram exatamente com os valores do manifesto `dados/md5_microdados_ed_basica_2025.txt`. A soma dos tamanhos dos CSVs é 513.687.640 bytes.

| Arquivo | Linhas | Colunas | Linhas MA (`SG_UF = MA`) | Escolas únicas MA |
|---|---:|---:|---:|---:|
| `Tabela_Escola_2025_V2.csv` | 214.192 | 290 | 13.226 | 13.226 |
| `Tabela_Matricula_2025_V2.csv` | 178.766 | 263 | 11.123 | 11.123 |
| `Tabela_Docente_2025_V2.csv` | 178.772 | 184 | 11.123 | 11.123 |
| `Tabela_Turma_2025_V2.csv` | 178.772 | 218 | 11.123 | 11.123 |
| `Tabela_Gestor_Escolar_2025_v2.csv` | 180.540 | 88 | 11.219 | 11.219 |
| `Tabela_Curso_Tecnico_2025_V2.csv` | 32.136 | 49 | 1.263 | 448 |

As tabelas de escola, matrícula, docente, turma e gestor abrangem 217 municípios no recorte observado. A tabela de cursos técnicos abrange 134 municípios no mesmo recorte; isso descreve a presença de linhas nessa tabela, não caracteriza por si só oferta zero nos demais municípios.

## Granularidade e relacionamentos

O manual descreve as tabelas como organizadas por estabelecimento e indica `CO_ENTIDADE` como chave de relacionamento. A verificação dos arquivos confirma `CO_ENTIDADE` único nas tabelas de escola, matrícula, docente, turma e gestor.

**Exceção — cursos técnicos:** `CO_ENTIDADE` se repete. A combinação `CO_ENTIDADE` + `CO_CURSO_EDUC_PROFISSIONAL` não apresentou duplicatas e não havia códigos vazios nessa combinação na verificação. Portanto, essa tabela não deve ser tratada como se tivesse uma linha por escola.

As chaves de escola das tabelas de matrícula, docente, turma, gestor e cursos técnicos foram comparadas com a tabela de escolas; não foram encontrados códigos sem correspondência.

## Localização e identificadores

As seis tabelas possuem `SG_UF`, `CO_UF`, `CO_MUNICIPIO`, `NO_MUNICIPIO`, `CO_ENTIDADE` e `NO_ENTIDADE`. O dicionário descreve:

- `CO_UF`: código da Unidade da Federação, numérico, tamanho 2.
- `CO_MUNICIPIO`: código do município, numérico, tamanho 7.
- `CO_ENTIDADE`: código da escola, numérico, tamanho 8.

Nos arquivos, todos esses códigos foram lidos sem valores vazios; os comprimentos observados foram 2, 7 e 8, respectivamente. Nos registros cuja sigla é `MA`, o valor observado de `CO_UF` é `21`. Para ETL, preservar esses identificadores como texto evita conversões numéricas desnecessárias.

## Campos inicialmente relevantes

Os nomes e definições abaixo foram localizados no dicionário e confirmados nos cabeçalhos dos CSVs:

| Tema | Tabela | Exemplos de variáveis |
|---|---|---|
| Identificação territorial e escolar | Todas | `SG_UF`, `CO_UF`, `CO_MUNICIPIO`, `NO_MUNICIPIO`, `CO_ENTIDADE`, `NO_ENTIDADE` |
| Rede e dependência administrativa | Escola | `CO_REDE`, `TP_DEPENDENCIA` |
| Situação de funcionamento | Escola | `TP_SITUACAO_FUNCIONAMENTO` |
| Infraestrutura | Escola | `IN_INTERNET`, `IN_BIBLIOTECA_SALA_LEITURA`, `IN_LABORATORIO_INFORMATICA`, variáveis `IN_AGUA_*`, `IN_ENERGIA_*` e `IN_ESGOTO_*` |
| Matrículas | Matrícula | `QT_MAT_BAS`, `QT_MAT_INF`, `QT_MAT_FUND`, `QT_MAT_MED` |
| Docentes | Docente | Variáveis `QT_DOC_*`, a selecionar após conferir definições e observações do dicionário |
| Turmas | Turma | Variáveis `QT_TUR_*`, a selecionar após conferir definições e observações do dicionário |
| Cursos técnicos | Curso técnico | `CO_CURSO_EDUC_PROFISSIONAL`, `QT_CURSO_TEC`, `QT_MAT_CURSO_TEC` |

No dicionário, `CO_REDE` indica `1 - Pública` e `2 - Privada`; `TP_DEPENDENCIA` distingue Federal, Estadual, Municipal e Privada. `QT_MAT_BAS`, `QT_MAT_INF`, `QT_MAT_FUND` e `QT_MAT_MED` descrevem quantidades de matrículas da Educação Básica, Educação Infantil, Ensino Fundamental e Ensino Médio Regular, respectivamente.

Para os indicadores de infraestrutura selecionados, o dicionário define `0 - Não` e `1 - Sim`. A situação de funcionamento está codificada como `1 - Em Atividade`, `2 - Paralisada`, `3 - Extinta (ano do Censo)` e `4 - Extinta em Anos Anteriores`.

## Alertas de qualidade e interpretação

1. **Valores em branco na infraestrutura:** nas nove variáveis de infraestrutura verificadas, todas as 33.652 linhas com esses campos em branco correspondem a escolas com situação 2 ou 3; todas as escolas em atividade tinham somente `0` ou `1`. No Maranhão, são 2.007 linhas: 1.847 paralisadas e 160 extintas no ano do Censo. Não converter brancos em zero. O universo dos indicadores deverá explicitar como escolas fora de atividade serão tratadas.
2. **Escolas sem linhas nas tabelas de matrícula/docente/turma:** 2.103 códigos de escolas maranhenses não apareceram na tabela de matrículas; 2.007 são escolas paralisadas ou extintas e 96 estão em atividade. Essas mesmas 96 escolas ativas também não têm linha nas tabelas de docentes e turmas, mas todas aparecem na tabela de gestores. As linhas existentes de matrícula no MA não têm vazios em `QT_MAT_BAS` e têm valor mínimo observado de 1; isso não estabelece, por si só, a regra para escolas sem linha. Não inferir zero matrículas, docentes ou turmas sem investigar a regra de divulgação e o universo de cada tabela.
3. **Variável docente com documentação divergente:** `QT_DOC_BAS_ESPEC_BIL_SURDOS` aparece no CSV sem valores em branco e possui valores positivos em 5.422 linhas, embora o dicionário marque `n` para a coleta de 2025. Não selecionar essa variável até reconciliar a divergência com a documentação oficial.
4. **Mudanças de nomenclatura/granularidade entre anos:** o dicionário contém variáveis de outras edições que não aparecem no CSV de 2025. Algumas têm notas explícitas de descontinuidade; o manual também informa integração de variáveis de região administrativa às variáveis de distrito. Não transportar campos entre anos sem revisar o dicionário correspondente.
5. **Codificação:** a leitura UTF-8 falhou e Windows-1252 funcionou na inspeção. Manter os arquivos originais intactos e registrar a codificação escolhida no ETL.
6. **Rótulos geográficos ausentes fora do Maranhão:** uma linha nas tabelas de escola, matrícula, docente, turma e gestor apresenta `SG_UF`, `NO_UF` e `NO_MUNICIPIO` vazios. Os códigos `CO_UF` e `CO_MUNICIPIO` estão preenchidos (`43` e `4319901`), assim como o identificador da escola; é o mesmo estabelecimento nas cinco tabelas. Não há linha correspondente na tabela de cursos técnicos. Como `CO_UF` não é `21`, essa linha não pertence ao recorte MA. Preservar o registro e não preencher seus rótulos por inferência.

Esta é uma inspeção estrutural inicial, não uma avaliação exaustiva de valores ausentes, duplicidades e regras de negócio em todas as colunas. Os microdados continuam preservados em `data/raw/`.

A seleção inicial de variáveis para escola, matrícula e docente está em [`variaveis_candidatas_2025.md`](variaveis_candidatas_2025.md); as regras finais de tratamento ainda serão validadas durante o ETL.
