# Bancos de dados utilizados

Recortes dos bancos usados pelos scripts da pasta `scripts/`, restritos a Pernambuco e separados por fonte: `tse/` (dados eleitorais), `ibge/` (municípios, população e PIB) e `malha/` (mapa dos municípios). Os nomes dos arquivos são os mesmos que os scripts procuram, então eles rodam sem baixar nada.

| Arquivo | Conteúdo | Recorte | Fonte |
|---|---|---|---|
| `tse/resultados_partido_municipio.csv.gz` | Votos por partido e município | PE, 2018, todos os cargos e turnos | TSE, via Base dos Dados (`br_tse_eleicoes.resultados_partido_municipio`) |
| `tse/partidos.csv.gz` | Partidos e composição das coligações | PE, 2018 | TSE, via Base dos Dados (`br_tse_eleicoes.partidos`) |
| `ibge/municipio.csv.gz` | Diretório de municípios, com mesorregiões | PE | IBGE, via Base dos Dados (`br_bd_diretorios_brasil.municipio`) |
| `ibge/populacao_municipio.csv.gz` | Estimativa da população | PE, 2018 | IBGE, via Base dos Dados (`br_ibge_populacao.municipio`) |
| `ibge/pib_municipio.csv.gz` | PIB municipal | PE, 2018 | IBGE, via Base dos Dados (`br_ibge_pib.municipio`) |
| `malha/malha_pe_municipios.json` | Malha dos 185 municípios (GeoJSON) | PE | IBGE, pelo repositório [tbrugz/geodata-br](https://github.com/tbrugz/geodata-br) |

Os arquivos da Base dos Dados foram obtidos em 06/12/2026 em `storage.googleapis.com/basedosdados-public/one-click-download/`. Os votos válidos para governador no 1º turno somam 3.783.165, como no TSE.
