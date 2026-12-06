# Levantamento inicial do projeto

**Data:** 06/12/2026  
**Escopo:** preparação do ambiente e identificação da fonte do Censo Escolar 2024.

## Ambiente

- Python 3.14.7 instalado e executável.
- Ambiente virtual criado em `.venv/`.
- Dependências instaladas e importadas com sucesso:
  - pandas 3.1.2
  - NumPy 2.5.5
  - Matplotlib 3.11.2
- Dependências registradas em `requirements.txt`.
- Repositório Git local inicializado.
- `.gitignore` criado. A validação com `git check-ignore` confirmou que arquivos em `data/raw/`, `.env` e `.venv/` são ignorados.

## Fonte identificada

O portal oficial do INEP lista os microdados do Censo Escolar da Educação Básica 2024:

- Página do Censo Escolar: <https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar>
- Pacote 2024: <https://download.inep.gov.br/dados_abertos/microdados_censo_escolar_2024.zip>

## Situação da obtenção e análise

O pacote ainda não está disponível localmente. A tentativa de conexão ao servidor de download foi encerrada pelo host remoto (conexão resetada). Portanto, ainda não foi possível confirmar o conteúdo do ZIP, identificar os arquivos internos ou consultar o dicionário de variáveis.

Nenhuma coluna ou regra de interpretação foi inferida. A análise dos campos de escolas, matrículas e infraestrutura depende do acesso ao pacote e à documentação oficial nele contida.

## Próximo passo

Obter o ZIP pela página oficial e colocá-lo em `data/raw/inep/`, sem alterar o arquivo original. Em seguida, inventariar o conteúdo do pacote e analisar o dicionário antes de escolher variáveis.
