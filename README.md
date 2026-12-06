# Dois polos ou duas faces do centro? A eleição para governador de Pernambuco em 2018

Repositório do artigo final da disciplina **Partidos Políticos e Eleições** (PPE, UFPE), semestre 2026.2, ministrada pelo Dr. Leon Queiroz Barbosa. Nosso trabalho investiga se a disputa pelo governo de Pernambuco em 2018 (1º turno) foi polarizada, isto é, se combinou concentração dos votos em duas candidaturas com distância ideológica entre elas, ou se foi uma competição entre duas forças ideologicamente próximas.

Fizemos uma pesquisa descritivo-inferencial com análise espacial: calculamos indicadores de concentração da competição (número efetivo de candidatos, conforme Guarnieri (2015), e a razão segundo/primeiro colocado, a razão SF), posicionamos as coligações na escala ideológica de Bolognesi, Ribeiro e Codato (2023) e mapeamos o resultado por município e por mesorregião.

## Estrutura

```
artigo/
  Trabalho PPE - 2018.docx            rascunho do artigo
metodologia/
  metodologia.md | metodologia.docx   seção "Métodos e Técnicas"
resultados/
  resultados_governador_PE_2018.docx  seção de resultados (tabelas e mapas)
  gerar_resultados_docx.js            gera o .docx acima a partir das figuras
mapas_governador_PE_2018/
  mapas_governador_PE_2018.R           mapas do mais votado por município
  indicadores_mesorregioes_PE_2018.R   NEC, razão SF, coligações e mesorregiões
  figuras/                             mapas (.png) e tabelas (.csv) gerados
```

## RESULTADOS

![Candidato mais votado por município](mapas_governador_PE_2018/figuras/mapa_final_artigo.png)

![Votos dos três mais votados por mesorregião](mapas_governador_PE_2018/figuras/mapa_mesorregioes.png)

![As dez cidades mais populosas](mapas_governador_PE_2018/figuras/mapa_principais_cidades.png)

## Limitações do trabalho

1. **Escala ideológica nacional.** A escala de Bolognesi, Ribeiro e Codato (2023) mede a percepção sobre os partidos em âmbito nacional e pode não captar as especificidades dos seus diretórios em Pernambuco.
2. **Média simples das coligações.** A média dá o mesmo peso a partidos de tamanhos muito diferentes; uma média ponderada pela bancada ou pelo tempo de TV poderia mudar a distância entre as chapas.
3. **Dados agregados.** Os votos são agregados por município, então não permitem inferências sobre o comportamento individual dos eleitores (risco de falácia ecológica).
4. **Só a dimensão ideológica.** Não medimos a polarização afetiva discutida por Fuks e Marques (2022), que exigiria dados de survey.
5. **Estudo descritivo, não causal.** As relações entre redutos, alianças locais e votação são coerências territoriais, não efeitos causais estimados.
6. **Um único turno e um único ano.** Analisamos apenas o 1º turno de 2018; a comparação com 2014 e 2022 mostraria se o padrão é estável.
7. **Fonte secundária dos dados.** Usamos a cópia pública do TSE mantida pela Base dos Dados e a malha do repositório tbrugz/geodata-br, e não o pacote `geobr`; conferimos os totais estaduais com os divulgados pelo TSE.

## Como reproduzir os mapas e indicadores

1. Instale o R (versão 4.1 ou superior) e os pacotes:

   ```r
   install.packages(c("sf", "tidyverse", "viridis", "ggrepel", "patchwork", "scales"))
   ```

2. Abra o R com a pasta `mapas_governador_PE_2018/` como diretório de trabalho e rode os dois scripts:

   ```r
   setwd("mapas_governador_PE_2018")
   source("mapas_governador_PE_2018.R")          # mapas por município
   source("indicadores_mesorregioes_PE_2018.R")  # indicadores e mapa das mesorregiões
   ```

   Os scripts baixam os dados sozinhos para a pasta `dados/` (que não vai para o repositório) e salvam as saídas em `figuras/`. É preciso estar conectado à internet na primeira execução.

3. (Opcional) Para gerar de novo o documento de resultados, com o Node.js instalado:

   ```bash
   cd resultados
   npm install docx
   node gerar_resultados_docx.js resultados_governador_PE_2018.docx
   ```

## Fontes dos dados

- **Votos:** Tribunal Superior Eleitoral (TSE), resultados do 1º turno de 2018 por partido e município, pela cópia pública da [Base dos Dados](https://basedosdados.org) (`br_tse_eleicoes.resultados_partido_municipio`). Os totais conferem com os divulgados pelo TSE. O script de mapas também aceita o arquivo oficial `votacao_candidato_munzona_2018_PE.csv` do TSE (variável `ARQUIVO_TSE`).
- **Coligações:** TSE (`br_tse_eleicoes.partidos`, Base dos Dados).
- **Malha municipal:** IBGE, pelo repositório [tbrugz/geodata-br](https://github.com/tbrugz/geodata-br).
- **Mesorregiões, população e PIB:** IBGE, pela Base dos Dados.
- **Classificação ideológica:** Bolognesi, Ribeiro e Codato (2023).

## Referências principais

- Almeida (2026). Material da disciplina em R: [ryallmeida/ppe](https://github.com/ryallmeida/ppe).
- Bolognesi, Ribeiro e Codato (2023). A new ideological classification of Brazilian political parties. *Dados*.
- Guarnieri (2015). Voto estratégico e competição.

A bibliografia completa está no artigo. Os PDFs dos textos lidos na disciplina não estão neste repositório por questões de direitos autorais.

## Licenças e Como Citar

Este repositório utiliza licenciamento duplo para adequar-se tanto à reprodutibilidade do código quanto à produção acadêmica:

* **Código-fonte (scripts R na pasta `metodologia/`):** Licenciado sob a [Licença MIT](LICENSE).
* **Conteúdo acadêmico (artigo em `artigo/`, mapas em `mapas_governador_PE_2018/` e resultados em `resultados/`):** Licenciado sob a [Creative Commons Atribuição 4.0 Internacional (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/deed.pt-br).

### Como citar este trabalho

> Santos, Melo, Batista e Andrade, 2026. *Artigo sobre polarização na eleição para governador de PE em 2018*. Repositório GitHub, 2026. Disponível em: https://github.com/BrunoMelov/PartidosPoliticosEleicoes-2026.2
