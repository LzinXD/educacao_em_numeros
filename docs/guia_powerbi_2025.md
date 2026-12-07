# Guia de Implementação — Power BI (Etapa 6, Piloto 2025)

Este guia orienta a construção do dashboard interativo no **Power BI Desktop** conectado ao Data Warehouse PostgreSQL (`educacao_numeros`, `schema dw`), garantindo consistência com as regras de universo e os números validados na Etapa 5 ([`analises_sql_2025.md`](analises_sql_2025.md)).

---

## 1. Conexão ao PostgreSQL

1. No Power BI Desktop, acesse **Obter Dados → Banco de dados → Banco de dados PostgreSQL**.
2. Preencha:
   - **Servidor:** `localhost` (ou o valor de `PGHOST` no `.env`, com porta `5432` se necessário).
   - **Banco de dados:** `educacao_numeros`.
   - **Modo de Conectividade:** `Importar` (*Import*).
3. Selecione as **7 tabelas do schema `dw`**:
   - `dw.dim_tempo`
   - `dw.dim_municipio`
   - `dw.dim_rede_ensino`
   - `dw.dim_escola`
   - `dw.fato_infraestrutura`
   - `dw.fato_matriculas`
   - `dw.fato_docentes`
4. Clique em **Carregar** (os dados já estão tratados e tipados pelo ETL e pelo PostgreSQL).

---

## 2. Modelo de Dados (Star Schema)

Na exibição de **Modelo** do Power BI, confira se os relacionamentos ficaram com cardinalidade **1 para muitos (`1:*`)** e direção de filtro único (da dimensão para o fato):

| Origem (Lado 1) | Destino (Lado *) | Coluna de ligação |
|---|---|---|
| `dw.dim_municipio` | `dw.dim_escola` | `co_municipio` |
| `dw.dim_rede_ensino` | `dw.dim_escola` | `tp_dependencia` |
| `dw.dim_escola` | `dw.fato_infraestrutura` | `co_entidade` |
| `dw.dim_escola` | `dw.fato_matriculas` | `co_entidade` |
| `dw.dim_escola` | `dw.fato_docentes` | `co_entidade` |
| `dw.dim_tempo` | `dw.fato_infraestrutura` | `nu_ano_censo` |
| `dw.dim_tempo` | `dw.fato_matriculas` | `nu_ano_censo` |
| `dw.dim_tempo` | `dw.fato_docentes` | `nu_ano_censo` |

> **Dica:** nas propriedades das colunas numéricas que são códigos ou ano (`nu_ano_censo`, `tp_dependencia`, `co_rede`, `tp_localizacao`, `tp_situacao_funcionamento`), defina **Resumo = Não resumir** para evitar somas acidentais em visuais.

---

## 3. Tabela de Medidas DAX (`_Medidas`)

Crie uma tabela dedicada para organizar as medidas (ex.: **Inserir Dados** → nome `_Medidas`, e depois oculte a coluna padrão).

### 3.1 Escolas
```dax
Total Escolas Cadastradas =
COUNTROWS('dw dim_escola')
```

```dax
Escolas em Atividade =
CALCULATE(
    COUNTROWS('dw fato_infraestrutura'),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] = 1
)
```

```dax
Escolas Paralisadas ou Extintas =
CALCULATE(
    COUNTROWS('dw fato_infraestrutura'),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] IN {2, 3, 4}
)
```

### 3.2 Matrículas e Docentes
```dax
Total Matrículas (Ed. Básica) =
SUM('dw fato_matriculas'[qt_mat_bas])
```

```dax
Matrículas Ed. Infantil =
SUM('dw fato_matriculas'[qt_mat_inf])
```

```dax
Matrículas Ens. Fundamental =
SUM('dw fato_matriculas'[qt_mat_fund])
```

```dax
Matrículas Ens. Médio =
SUM('dw fato_matriculas'[qt_mat_med])
```

```dax
Matrículas Ed. Profissional =
SUM('dw fato_matriculas'[qt_mat_prof])
```

```dax
Matrículas EJA =
SUM('dw fato_matriculas'[qt_mat_eja])
```

```dax
Matrículas Ed. Especial =
SUM('dw fato_matriculas'[qt_mat_esp])
```

```dax
Total Docentes (Ed. Básica) =
SUM('dw fato_docentes'[qt_doc_bas])
```

> **Atenção:** não some `Ed. Profissional`, `EJA` e `Ed. Especial` entre si ou com `Ed. Básica`, pois há sobreposição entre etapas e modalidades.

### 3.3 Infraestrutura Escolar (Universo: Escolas em Atividade)
Todas as proporções abaixo filtram explicitamente `tp_situacao_funcionamento = 1`, preservando a regra de não distorcer o denominador com escolas paralisadas/extintas.

```dax
% Escolas com Internet =
CALCULATE(
    AVERAGE('dw fato_infraestrutura'[in_internet]),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] = 1
)
```

```dax
% Escolas com Biblioteca/Sala de Leitura =
CALCULATE(
    AVERAGE('dw fato_infraestrutura'[in_biblioteca_sala_leitura]),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] = 1
)
```

```dax
% Escolas com Lab. Informática =
CALCULATE(
    AVERAGE('dw fato_infraestrutura'[in_laboratorio_informatica]),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] = 1
)
```

```dax
% Escolas com Água Potável =
CALCULATE(
    AVERAGE('dw fato_infraestrutura'[in_agua_potavel]),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] = 1
)
```

```dax
% Escolas Sem Esgoto =
CALCULATE(
    AVERAGE('dw fato_infraestrutura'[in_esgoto_inexistente]),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] = 1
)
```

```dax
% Escolas Sem Água =
CALCULATE(
    AVERAGE('dw fato_infraestrutura'[in_agua_inexistente]),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] = 1
)
```

```dax
% Escolas Sem Energia =
CALCULATE(
    AVERAGE('dw fato_infraestrutura'[in_energia_inexistente]),
    'dw fato_infraestrutura'[tp_situacao_funcionamento] = 1
)
```

*(Formate todas as medidas `% ...` como **Porcentagem** com 2 casas decimais.)*

---

## 4. Estrutura sugerida de páginas e filtros

### Filtros (Segmentações) recomendados em todas as páginas
- **Ano (`dim_tempo[nu_ano_censo]`)**
- **Município (`dim_municipio[no_municipio]`)**
- **Rede / Dependência (`dim_rede_ensino[ds_rede]`, `ds_dependencia`)**
- **Localização (`dim_escola[ds_localizacao]`: Urbana / Rural)**

### Páginas sugeridas
1. **Visão Geral — Maranhão (2025):**
   - Cartões KPI: `Escolas em Atividade`, `Escolas Paralisadas ou Extintas`, `Total Matrículas (Ed. Básica)`, `Total Docentes (Ed. Básica)`.
   - Gráfico de barras: Matrículas por etapa regular (`Infantil`, `Fundamental`, `Médio`) + bloco separado com modalidades transversais (`EJA`, `Profissional`, `Especial`).
   - Gráfico de rosca/barras: Escolas e matrículas por rede (`Pública` vs. `Privada`) e dependência (`Municipal`, `Estadual`, `Privada`, `Federal`).
2. **Infraestrutura e Desigualdade Urbano × Rural:**
   - Cartões KPI de infraestrutura (`% Internet`, `% Água Potável`, `% Biblioteca`, `% Lab. Informática`, `% Sem Esgoto`).
   - Gráfico de barras agrupadas comparando **Urbana vs. Rural** para esses indicadores.
   - Ranking de municípios com maiores e menores percentuais de acesso à internet e saneamento.
3. **Explorador Municipal:**
   - Tabela/Matriz detalhada por `no_municipio` com `Escolas em Atividade`, `Total Matrículas (Ed. Básica)`, `Total Docentes (Ed. Básica)`, `% Internet`, `% Biblioteca`, `% Água Potável` e `% Sem Esgoto`.

---

## 5. Checklist de validação numérica (sem filtros aplicados)

Após montar os cartões no Power BI, confira se os números batem exatamente com os resultados validados no PostgreSQL:

| Medida | Valor esperado (MA 2025) |
|---|---:|
| `Total Escolas Cadastradas` | **13.226** |
| `Escolas em Atividade` | **11.219** |
| `Escolas Paralisadas ou Extintas` | **2.007** |
| `Total Matrículas (Ed. Básica)` | **1.821.863** |
| `Total Docentes (Ed. Básica)` | **130.782** |
| `% Escolas com Internet` | **86,11%** |
| `% Escolas com Biblioteca/Sala de Leitura` | **29,94%** |
| `% Escolas com Lab. Informática` | **9,77%** |
| `% Escolas com Água Potável` | **91,22%** |
| `% Escolas Sem Esgoto` | **7,51%** |

Salve o arquivo do projeto em `powerbi/educacao_ma_2025.pbix`.
