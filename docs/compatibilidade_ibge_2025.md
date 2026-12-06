# Compatibilidade da fonte complementar do IBGE — 2025

## Fonte consultada

- Instituição: Instituto Brasileiro de Geografia e Estatística (IBGE).
- Sistema: [SIDRA](https://sidra.ibge.gov.br/tabela/6579).
- Tabela 6579: **População residente estimada**.
- Variável `9324`: população residente estimada.
- Recorte: nível territorial municipal (`n6`), municípios da Unidade da Federação de código `21` (Maranhão), ano `2025`.
- Unidade de medida retornada: pessoas.
- Consulta à API SIDRA: <https://apisidra.ibge.gov.br/values/t/6579/n6/in%20n3%2021/v/9324/p/2025>.

Na resposta da API, o código municipal está em `D1C`, o nome em `D1N`, o valor em `V` e o período em `D3C`. A consulta retornou registros para 2025 e a variável 9324.

## Validação dos códigos com o INEP

A lista de códigos `D1C` da consulta foi comparada com os valores distintos de `CO_MUNICIPIO` na tabela `Tabela_Escola_2025_V2.csv`, filtrando o Maranhão por `SG_UF = MA`.

| Verificação | Resultado |
|---|---:|
| Registros retornados pelo SIDRA | 217 |
| Códigos municipais distintos no SIDRA | 217 |
| Códigos municipais distintos no INEP (MA) | 217 |
| Códigos duplicados no SIDRA | 0 |
| Códigos no SIDRA sem correspondência no INEP | 0 |
| Códigos no INEP sem correspondência no SIDRA | 0 |
| Resultado da comparação de conjuntos | Correspondência exata |

Assim, os códigos são compatíveis para relacionar os dados no nível municipal no recorte consultado. A checagem foi feita como texto, preservando os códigos de sete dígitos.

## Uso e limitações

- A fonte oferece população residente total estimada por município em 2025; não fornece, nesta consulta, população por faixa etária.
- O dado pode contextualizar a dimensão populacional dos municípios, mas **não será usado como denominador para taxas de escolarização**. Essas taxas exigem uma população de referência apropriada por faixa etária.
- A comparação realizada valida a cobertura e os códigos municipais. Antes de qualquer indicador que combine população e Censo Escolar, ainda é necessário documentar os períodos de referência das duas fontes e avaliar se são adequados ao indicador.
- A consulta foi feita à API do SIDRA em 06/12/2026. Nenhum arquivo de população foi salvo em `data/raw/ibge/`; a URL acima permite reproduzir a consulta.
