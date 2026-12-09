# Desmatamento na Amazônia Legal: Projeto Final de Data Science (3ª VA)

Disciplina de Data Science · Engenharia de Software · UniEVANGÉLICA

## Vídeo do pitch

**Link do vídeo:** https://www.youtube.com/watch?v=QWb_2uYKrZg (YouTube, não listado)

Slides: [`docs/pitch_slides.pdf`](docs/pitch_slides.pdf) · Roteiro com a fala de cada integrante: [`docs/roteiro_pitch.md`](docs/roteiro_pitch.md)

## Resultado em uma frase (Big Idea)

Entre 2022 e 2025 o desmatamento anual na Amazônia Legal caiu 59%, e o rebanho bovino continuou acima de 100 milhões de cabeças: proteger a floresta não exige frear a pecuária. Por isso, governos e frigoríficos devem concentrar fiscalização e rastreabilidade do gado nos 4 estados que somam 85% da perda (Pará, Mato Grosso, Amazonas e Rondônia).

![Painel final](figuras/painel_final.png)

| Hipótese | Resultado |
|---|---|
| Os estados que mais desmataram foram os que mais ganharam bois | **Confirmada:** r = 0,81 entre os 9 estados |
| Ano a ano, o rebanho sobe e desce com o desmatamento | **Refutada:** o rebanho cresceu 46% em linha quase reta; o desmatamento oscilou |
| Pelo tamanho do território, o ranking muda | **Confirmada:** Rondônia perdeu 7,1% da sua área, o maior peso relativo |
| O desmatamento mudou de lugar | **Confirmada:** a fatia do Amazonas subiu de 7% para 17% |

Resumo executivo de uma página: [`docs/resumo_executivo.pdf`](docs/resumo_executivo.pdf)

## Tema e pergunta-guia

**Tema:** desmatamento na Amazônia Legal, a partir dos incrementos anuais mapeados pelo INPE/PRODES (2008 a 2025). É o mesmo tema e o mesmo dataset do trabalho de limpeza de dados.

**Pergunta-guia:** o avanço do rebanho bovino acompanha o desmatamento nos estados da Amazônia Legal, e quais estados concentram a perda de floresta quando se considera o tamanho do território?

## Integrantes

Cada integrante preenche a própria linha, no próprio commit.

| Integrante | Usuário no GitHub | Parte em que mais contribuiu |
|---|---|---|
| Clara Luz Lopes Dias da Cruz | [claraluzlopes](https://github.com/claraluzlopes) | Revisão da pergunta-guia (CP1) |
| Matheus Abrão Flores | [maflores04](https://github.com/maflores04)  | Conferência das fontes de dados (CP1) |
| Vinicius Santos Pereira | [VintraDev](https://github.com/VintraDev) | Conferência dos merges e validação da integração (CP1) |
| Vitor de Aguiar Adrião | [vitoradriao](https://github.com/vitoradriao) | Estrutura do repositório, extração/integração (CP1) e banco SQLite/consultas (CP2) |

## Fontes de dados

O tema não está na lista de sugestões do enunciado, então as fontes abaixo seguem para aprovação no CP1.

| Papel | Fonte | Publicador | Link | Data da coleta | Formato | Arquivo bruto |
|---|---|---|---|---|---|---|
| Principal | Incremento no desmatamento da Amazônia Legal a partir de 2008 (PRODES), camada `prodes-legal-amz:yearly_deforestation` | INPE / TerraBrasilis | [metadados](https://terrabrasilis.dpi.inpe.br/geonetwork/srv/eng/catalog.search#/metadata/a5220c18-f7fa-4e3e-b39b-feeb3ccc4830) · [API WFS](https://terrabrasilis.dpi.inpe.br/geoserver/ows) | 13/10/2026 | API WFS (JSON), salvo em CSV | `prodes_incrementos_2008_2025_bruto.csv.gz` |
| Nova 1 | Pesquisa da Pecuária Municipal (PPM), tabela 3939: efetivo do rebanho bovino por UF, 2008 a 2025 | IBGE / SIDRA | [tabela 3939](https://sidra.ibge.gov.br/tabela/3939) · [API](https://apisidra.ibge.gov.br/values/t/3939/n3/all/v/105/p/2008-2025/c79/2670) | 01/12/2026 | API JSON | `ibge_sidra_3939_rebanho_bovino.json` |
| Nova 2 | API de Localidades: UFs (código, sigla, nome e região) | IBGE | [documentação](https://servicodados.ibge.gov.br/api/docs/localidades) · [API](https://servicodados.ibge.gov.br/api/v1/localidades/estados) | 01/12/2026 | API JSON | `ibge_localidades_estados.json` |
| Nova 3 | Censo 2022, tabela 4714: população residente e área territorial por UF | IBGE / SIDRA | [tabela 4714](https://sidra.ibge.gov.br/tabela/4714) · [API](https://apisidra.ibge.gov.br/values/t/4714/n3/all/v/93,6318/p/2022) | 01/12/2026 | API JSON | `ibge_sidra_4714_censo2022.json` |

As três fontes novas são do IBGE, um publicador diferente da fonte principal (INPE).

**Chave de junção:** UF + ano. O PRODES usa a sigla da UF (`PA`) e o SIDRA usa o código IBGE (`15`). A API de Localidades faz a ponte entre as duas.

**Dados brutos:** ficam em `dados/brutos/`. O CSV original do PRODES tem 102 MB, acima do limite de 100 MB do GitHub, então está compactado em `.csv.gz` (36 MB). O pandas lê esse arquivo direto. A proveniência da coleta do PRODES (URLs paginadas e hashes SHA-256) está em `dados/brutos/prodes_proveniencia.json`.

**Licenças:** PRODES sob CC BY-SA 4.0, conforme os metadados do INPE. Dados do IBGE são públicos.

## Estrutura

```
README.md
requirements.txt
dados/
  brutos/                      # respostas originais das fontes
  tratados/                    # CSVs após limpeza e integração
  projeto.db                   # banco SQLite (gerado pelo notebook 02)
notebooks/
  01_extracao_integracao.ipynb # extração, limpeza e junções validadas
  02_etl_sql.ipynb             # carga no SQLite e consultas
  03_eda_visualizacao.ipynb    # hipóteses, 8 gráficos, antes e depois, painel final
sql/
  consultas.sql                # as 8 consultas, comentadas
figuras/                       # gráficos em PNG gerados pelo notebook 03
docs/
  dicionario_dados.md          # tabelas, colunas, tipos e métricas
  fluxo_pipeline.md / .png     # diagrama do fluxo do pipeline
  resumo_executivo.pdf         # uma página: Big Idea, gráficos, recomendações, limitações
  pitch_slides.pdf             # slides do pitch
  roteiro_pitch.md             # roteiro do vídeo, com a fala de cada integrante
  src/                         # HTML de onde saem os PDFs e o diagrama
```

Documentação: [dicionário de dados](docs/dicionario_dados.md) · [fluxo do pipeline](docs/fluxo_pipeline.md)

## Como rodar

```
python -m venv .venv
.venv\Scripts\activate          # no Linux/Mac: source .venv/bin/activate
pip install -r requirements.txt
jupyter notebook
```

Rode os notebooks **na ordem**, cada um com `Kernel → Restart & Run All`:

1. `notebooks/01_extracao_integracao.ipynb`: lê `dados/brutos/`, limpa, integra e grava `dados/tratados/*.csv`.
2. `notebooks/02_etl_sql.ipynb`: cria `dados/projeto.db` do zero a partir dos CSVs e executa as consultas.
3. `notebooks/03_eda_visualizacao.ipynb`: lê o banco pelas consultas de `sql/consultas.sql` e grava os gráficos em `figuras/`.

As respostas das APIs já estão em `dados/brutos/`, então não é preciso internet. Para rodar tudo de uma vez pelo terminal:

```
jupyter nbconvert --to notebook --execute --inplace notebooks/01_extracao_integracao.ipynb notebooks/02_etl_sql.ipynb notebooks/03_eda_visualizacao.ipynb
```

Os PDFs de `docs/` saem dos HTML de `docs/src/` (abrir no navegador e imprimir em PDF, sem margens).

## Andamento

- [x] CP1: fontes escolhidas e primeiro merge validado (`notebooks/01_extracao_integracao.ipynb`)
  - [x] Notebook roda do início ao fim (Kernel → Restart & Run All), verificado em 01/12/2026
  - [x] Links, datas de coleta e formatos das fontes conferidos (responsável: Matheus)
  - [x] Merges conferidos: nenhum multiplicou linhas e os registros sem par estão explicados (responsável: Vinicius)
  - [x] Pergunta-guia revisada pelo grupo (responsável: Clara)
  - [x] Todo integrante tem pelo menos um commit
- [x] CP2: banco SQLite e consultas (`notebooks/01_extracao_integracao.ipynb` concluído com `inner`, `left`, `concat` e `join`; `notebooks/02_etl_sql.ipynb`; `sql/consultas.sql`; `dados/projeto.db`)
- [x] CP3: perguntas, hipóteses, gráficos e painel (`notebooks/03_eda_visualizacao.ipynb`)
- [ ] Entrega final
  - [x] Notebooks 01, 02 e 03 rodam do início ao fim (Restart & Run All), verificado em 08/12/2026
  - [x] `sql/consultas.sql` com as 8 consultas e `dados/projeto.db`
  - [x] Dicionário de dados e diagrama do fluxo do pipeline
  - [x] Resumo executivo (1 página) e slides do pitch em PDF
  - [x] Vídeo do pitch gravado e link colado acima
  - [x] Link do vídeo abre sem login (não listado), verificado em 09/12/2026
  - [ ] Link do vídeo colado no campo de texto da tarefa
  - [ ] Cada integrante atualiza a própria linha na tabela de integrantes, no próprio commit
