# Análises SQL — Piloto Censo Escolar 2025 (Maranhão)

**Script de referência:** [`sql/06_analises_2025.sql`](../sql/06_analises_2025.sql)  
**Banco consultado:** PostgreSQL `educacao_numeros` (`schema dw`), após carga e validação da Etapa 4.

---

## Regras de universo e interpretação

1. **Infraestrutura escolar:** os percentuais consideram apenas as **11.219 escolas em atividade** (`tp_situacao_funcionamento = 1`). As **2.007 escolas paralisadas ou extintas** permanecem na base com valores `NULL` e não entram no denominador para não distorcer os indicadores.
2. **Matrículas por etapa e modalidade:** `qt_mat_prof`, `qt_mat_eja` e `qt_mat_esp` podem se sobrepor às etapas regulares e a `qt_mat_bas`. Por isso, são apresentadas separadamente e **não** devem ser somadas entre si.
3. **Ausências em matrículas e docentes:** as **96 escolas em atividade** sem linha em `dw.fato_matriculas` e `dw.fato_docentes` não foram imputadas como zero.
4. **Série histórica:** como o piloto atual contém apenas o ano de **2025**, a análise de evolução temporal entre anos ficará para a expansão futura (2020–2024).

---

## 1. Panorama geral das escolas (situação de funcionamento)

| Situação | Código | Total de escolas | % |
|---|---:|---:|---:|
| Em Atividade | 1 | 11.219 | 84,83% |
| Paralisada | 2 | 1.847 | 13,96% |
| Extinta no ano do Censo | 3 | 160 | 1,21% |
| **Total cadastrado no MA** | — | **13.226** | **100,00%** |

---

## 2. Escolas por município (maiores e menores quantidades em atividade)

- **Top 5 com mais escolas em atividade:** São Luís (735), Caxias (239), São José de Ribamar (227), Imperatriz (208) e Barra do Corda (196).
- **Menores quantidades em atividade:** Nova Iorque (6), Nova Colinas (7), São Pedro dos Crentes (7), Feira Nova do Maranhão (8) e Sambaíba (10).

---

## 3. Comparação entre redes e dependências administrativas

| Rede | Dependência | Escolas ativas | Matrículas (`qt_mat_bas`) | Docentes (`qt_doc_bas`) |
|---|---|---:|---:|---:|
| Pública | Federal | 31 | 15.843 | 1.513 |
| Pública | Estadual | 1.060 | 304.957 | 19.428 |
| Pública | Municipal | 8.989 | 1.259.991 | 94.010 |
| Privada | Privada | 1.139 | 241.072 | 15.831 |
| **Total** | — | **11.219** | **1.821.863** | **130.782** |

A rede **municipal** concentra **80,12%** das escolas em atividade (8.989 de 11.219) e **69,16%** das matrículas da Educação Básica no estado.

---

## 4. Matrículas por etapa de ensino e modalidades transversais

Universo: **11.123 escolas** com registro em `dw.fato_matriculas`.

| Indicador | Coluna | Total de matrículas |
|---|---|---:|
| Educação Básica (total de referência) | `qt_mat_bas` | 1.821.863 |
| Educação Infantil | `qt_mat_inf` | 375.458 |
| Ensino Fundamental | `qt_mat_fund` | 1.003.876 |
| Ensino Médio Regular | `qt_mat_med` | 286.403 |
| Educação Profissional *(pode sobrepor)* | `qt_mat_prof` | 130.969 |
| EJA *(pode sobrepor)* | `qt_mat_eja` | 134.643 |
| Educação Especial *(transversal)* | `qt_mat_esp` | 86.566 |

---

## 5. Distribuição de matrículas e docentes por município

- **Maiores concentrações:** São Luís lidera com **234.276** matrículas (**12,86%** do estado) e **14.770** docentes, seguida por Imperatriz (**68.746** matrículas; **3,77%**), São José de Ribamar (**55.196**; **3,03%**), Timon (**43.196**; **2,37%**) e Caxias (**39.685**; **2,18%**).
- **Menores volumes:** São Félix de Balsas (**910** matrículas; **90** docentes), Nova Iorque (**1.071**; **85**), Sucupira do Riachão (**1.218**; **129**), Sambaíba (**1.257**; **98**) e Nova Colinas (**1.281**; **97**).

---

## 6. Indicadores de infraestrutura escolar (escolas em atividade)

Universo: **11.219 escolas em atividade**.

| Indicador | Geral MA (%) | Urbana (4.193) | Rural (7.026) |
|---|---:|---:|---:|
| Acesso à internet | 86,11% | 97,62% | 79,25% |
| Biblioteca ou sala de leitura | 29,94% | 54,85% | 15,07% |
| Laboratório de informática | 9,77% | 20,49% | 3,37% |
| Água potável | 91,22% | 97,85% | 87,26% |
| Sem abastecimento de água | 3,40% | — | — |
| Sem energia elétrica | 0,50% | — | — |
| Sem esgotamento sanitário | 7,51% | 1,72% | 10,96% |

Observa-se forte disparidade entre as zonas **urbana** e **rural**, especialmente em **biblioteca/sala de leitura** (54,85% vs. 15,07%), **laboratório de informática** (20,49% vs. 3,37%) e **ausência de esgotamento sanitário** (1,72% vs. 10,96%).

---

## 7. Extremos municipais em infraestrutura (acesso à internet)

- **100% de escolas ativas com internet (exemplos com maior rede):** Tutóia (81/81), Lago da Pedra (68/68), Pindaré-Mirim (63/63), São Domingos do Maranhão (59/59), Presidente Sarney (49/49).
- **Menores percentuais observados:** Marajá do Sena (32,50%; 13/40), Jenipapo dos Vieiras (32,61%; 30/92), Presidente Vargas (37,50%; 18/48), Alto Parnaíba (41,38%; 12/29) e Paulo Ramos (44,74%; 17/38).
