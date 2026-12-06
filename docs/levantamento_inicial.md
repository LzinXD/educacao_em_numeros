# Levantamento inicial do projeto

**Data:** 06/12/2026  
**Escopo:** ambiente, obtenção e primeira inspeção estrutural dos microdados do Censo Escolar 2025.

## Ambiente

- Python 3.14.7 e ambiente virtual `.venv/`.
- Dependências instaladas e validadas: pandas 3.1.2, NumPy 2.5.5, Matplotlib 3.11.2 e openpyxl 3.1.5; ferramentas de execução dos notebooks também estão em `requirements.txt`.
- Requisitos registrados em `requirements.txt`.
- Repositório Git local inicializado.
- `.gitignore` validado para dados brutos, ambiente virtual, segredos e downloads temporários.

## Fonte e pacote

- Fonte oficial: [Microdados do Censo Escolar — INEP](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar).
- Ano-piloto: 2025.
- Pacote extraído em `data/raw/inep/microdados_censo_escolar_2025_v2/`.
- Manual do usuário: versão 2, julho de 2026.
- Os seis arquivos CSV conferem com os hashes MD5 fornecidos pelo INEP.

## Primeiros achados

O manual descreve CSV delimitado por ponto e vírgula e bases organizadas no nível do estabelecimento de ensino, relacionadas por `CO_ENTIDADE`. A leitura com UTF-8 falhou; a inspeção inicial foi possível usando Windows-1252 (`cp1252`). As colunas geográficas (`SG_UF`, `CO_UF`, `CO_MUNICIPIO`) e `CO_ENTIDADE` estão presentes nas seis tabelas; nos registros de MA, `CO_UF` é `21`.

A tabela de cursos técnicos possui mais de uma linha por escola: a combinação `CO_ENTIDADE` + `CO_CURSO_EDUC_PROFISSIONAL` não apresentou duplicatas. Nas demais cinco tabelas, `CO_ENTIDADE` é único. Nenhuma chave das cinco tabelas relacionadas apresentou código de escola inexistente na tabela de escolas.

Na tabela de escolas, os indicadores de infraestrutura selecionados têm valores `0`/`1` nas escolas em atividade. Os valores em branco observados para esses campos correspondem às escolas paralisadas ou extintas; não devem ser convertidos automaticamente em zero. Além disso, as mesmas 96 escolas maranhenses em atividade não possuem linha nas tabelas de matrícula, docente ou turma, embora apareçam na tabela de gestores. A ausência de linha não foi interpretada como zero.

Há uma divergência a investigar antes de usar `QT_DOC_BAS_ESPEC_BIL_SURDOS`: o dicionário marca que a variável não foi coletada em 2025, mas a coluna aparece no CSV de docentes com valores positivos em 5.422 registros (315 no MA). Ela não foi selecionada para o ETL inicial.

Os detalhes, contagens por tabela e variáveis de interesse estão em [`estrutura_microdados_2025.md`](estrutura_microdados_2025.md). Esta inspeção não representa validação exaustiva de todas as variáveis.

A seleção inicial aprovada de campos para escola, matrícula e docente está em [`variaveis_candidatas_2025.md`](variaveis_candidatas_2025.md). As saídas tratadas estão em `data/processed/inep/2025/`, com regras e contagens em [`etl_censo_2025.md`](etl_censo_2025.md).

## Exploração inicial com Pandas

O notebook [`01_exploracao_2025.ipynb`](../notebooks/01_exploracao_2025.ipynb) foi executado com sucesso no ambiente `.venv`. A leitura de chaves nas seis tabelas não encontrou identificadores vazios nem chaves sem correspondência na tabela de escolas; as chaves de escola são únicas em cinco tabelas e escola-curso é única em cursos técnicos. Foi identificado um registro nacional com rótulos geográficos vazios em cinco tabelas; seus códigos indicam que não pertence ao Maranhão. No recorte maranhense, as mesmas 96 escolas em atividade não têm linha em matrículas, docentes e turmas, embora apareçam em gestores. As ocorrências estão documentadas e não foram imputadas.

## Fonte complementar do IBGE

A população residente estimada de 2025 na tabela SIDRA 6579 foi consultada por município. Os 217 códigos do Maranhão coincidem com os códigos `CO_MUNICIPIO` do INEP. A fonte e os limites de uso estão documentados em [`compatibilidade_ibge_2025.md`](compatibilidade_ibge_2025.md). A consulta não foi salva como arquivo bruto local.

## ETL inicial

O ETL para Escola, Matrícula e Docente foi executado e validado. As saídas têm 13.226, 11.123 e 11.123 linhas, respectivamente, e estão em `data/processed/inep/2025/`. O script revalida os hashes MD5 dos arquivos usados e cria `etl_manifest.json` com contagens e limitações. Detalhes de execução em [`etl_censo_2025.md`](etl_censo_2025.md).
