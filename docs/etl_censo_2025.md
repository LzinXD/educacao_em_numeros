# ETL inicial — Censo Escolar 2025, Maranhão

## Escopo

O script `src/etl/process_censo_2025.py` implementa a primeira carga processada com as três tabelas aprovadas para o piloto: escola, matrícula e docente. Cada saída mantém a granularidade e as chaves da tabela de origem; não há junção entre elas nesta etapa.

Ficam fora deste ETL inicial as tabelas de turma, gestor escolar e cursos técnicos. A tabela de cursos técnicos tem granularidade escola + curso e exige uma transformação separada. A variável `QT_DOC_BAS_ESPEC_BIL_SURDOS` também fica excluída até a divergência com o dicionário oficial ser esclarecida.

## Regras aplicadas

1. Validar os hashes MD5 dos três CSVs selecionados contra o manifesto oficial do INEP antes de processar.
2. Ler os CSVs originais com delimitador `;`, codificação `cp1252` e valores/códigos inicialmente preservados como texto.
3. Filtrar `SG_UF = MA` e validar `CO_UF = 21`, ano 2025 e comprimentos dos códigos municipais/escolares.
4. Preservar `CO_UF`, `CO_MUNICIPIO` e `CO_ENTIDADE` como texto. Converter apenas as variáveis quantitativas e categóricas documentadas para inteiro anulável (`Int64`).
5. Manter campos em branco como ausentes (`<NA>` durante o processamento e campo vazio no CSV de saída); nunca preencher com zero.
6. Validar categorias, chaves únicas por escola e correspondência dos códigos das tabelas de matrícula/docente com a tabela de escolas.
7. Exportar as três tabelas separadamente em UTF-8, mantendo `;` como delimitador. Não fazer join, assim as escolas sem linhas em tabela de fatos não desaparecem nem ganham medidas artificiais.

## Saídas validadas

Diretório: `data/processed/inep/2025/`.

| Arquivo | Linhas Maranhão | Colunas |
|---|---:|---:|
| `escolas_ma_2025.csv` | 13.226 | 28 |
| `matriculas_ma_2025.csv` | 11.123 | 13 |
| `docentes_ma_2025.csv` | 11.123 | 7 |
| `etl_manifest.json` | — | resumo da execução, verificações e contagens |

As três saídas abrangem os mesmos 217 municípios e mantêm `CO_ENTIDADE` único dentro de cada tabela. O manifesto registra os hashes das fontes utilizadas, contagens antes/depois do filtro e as 96 escolas em atividade sem linha nas tabelas de matrícula/docente. As escolas permanecem na tabela de escolas; nenhuma linha foi sintetizada nas tabelas de matrícula ou docente.

Na saída de escola, 2.007 linhas têm os indicadores de infraestrutura vazios: são escolas paralisadas ou extintas, conforme o perfil validado. Esses valores continuam vazios, não zero.

## Executar

Na raiz do repositório, com o ambiente virtual preparado:

```powershell
.\.venv\Scripts\python.exe src/etl/process_censo_2025.py
```

O script não sobrescreve saídas existentes por padrão. Para regenerá-las explicitamente:

```powershell
.\.venv\Scripts\python.exe src/etl/process_censo_2025.py --overwrite
```

## Testes

Os testes unitários validam o filtro MA e o código UF, a preservação de vazios como ausentes, a validação das chaves e a checagem MD5:

```powershell
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

Os arquivos em `data/raw/` permanecem intactos e ignorados pelo Git. A documentação da seleção e das limitações está em [`variaveis_candidatas_2025.md`](variaveis_candidatas_2025.md) e [`estrutura_microdados_2025.md`](estrutura_microdados_2025.md).
