# Bancos de dados utilizados

Recortes dos bancos usados pelos scripts da pasta `mapas_governador_PE_2018/`, restritos a Pernambuco. Os nomes dos arquivos são os mesmos que os scripts procuram aqui, então eles rodam sem baixar nada.

| Arquivo | Conteúdo | Recorte | Fonte |
|---|---|---|---|
| `resultados_partido_municipio.csv.gz` | Votos por partido e município | PE, 2018, todos os cargos e turnos | TSE, via Base dos Dados (`br_tse_eleicoes.resultados_partido_municipio`) |
| `partidos.csv.gz` | Partidos e composição das coligações | PE, 2018 | TSE, via Base dos Dados (`br_tse_eleicoes.partidos`) |
| `municipio.csv.gz` | Diretório de municípios, com mesorregiões | PE | IBGE, via Base dos Dados (`br_bd_diretorios_brasil.municipio`) |
| `populacao_municipio.csv.gz` | Estimativa da população | PE, 2018 | IBGE, via Base dos Dados (`br_ibge_populacao.municipio`) |
| `pib_municipio.csv.gz` | PIB municipal | PE, 2018 | IBGE, via Base dos Dados (`br_ibge_pib.municipio`) |
| `malha_pe_municipios.json` | Malha dos 185 municípios (GeoJSON) | PE | IBGE, pelo repositório [tbrugz/geodata-br](https://github.com/tbrugz/geodata-br) |

Os arquivos da Base dos Dados foram obtidos em 06/12/2026 em `storage.googleapis.com/basedosdados-public/one-click-download/`. Os votos válidos para governador no 1º turno somam 3.783.165, como no TSE.
