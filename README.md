# Polarização na eleição para governador de Pernambuco em 2018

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

Em resumo, não encontramos polarização. A disputa foi **concentrada em duas forças**, mas essas forças estavam **ideologicamente próximas**, o que aproxima o caso da competição estratégica descrita por Cox (1997) e Guarnieri (2015) e do pluralismo moderado de Sartori (1976). A análise completa está em [`resultados/resultados_governador_PE_2018.docx`](resultados/resultados_governador_PE_2018.docx).

### 1. Distância ideológica entre as coligações

| Candidatura | Partido (nota) | Coligação | Nº de partidos | Média da coligação |
|---|---|---|---|---|
| Paulo Câmara | PSB (4,05) | Frente Popular de Pernambuco | 13 | 6,44 |
| Armando Monteiro | PTB (6,10) | Pernambuco Vai Mudar | 13 | 7,14 |
| Maurício Rands | PROS (7,47) | O Pernambuco que Você Quer | 3 | 5,90 |
| Júlio Lóssio | REDE (4,77) | sem coligação | 1 | 4,77 |
| Dani Portela | PSOL (1,28) | A Esperança Não Tem Medo | 2 | 1,10 |
| Simone Fontana | PSTU (0,51) | sem coligação | 1 | 0,51 |

Escala de 0 (extrema esquerda) a 10 (extrema direita) de Bolognesi, Ribeiro e Codato (2023). Pelo partido do candidato, a distância entre as duas forças principais foi de 2,05 pontos (centro-esquerda contra centro-direita). Pela média das coligações, cai para 0,71 ponto, porque 10 dos 13 partidos da Frente Popular têm nota maior que a do PTB. Os partidos mais extremos (PSOL e PSTU) concorreram isolados e somaram cerca de 5% dos votos.

### 2. Concentração da competição no estado

| Candidato | Partido | % dos votos válidos |
|---|---|---|
| Paulo Câmara | PSB | 50,7 |
| Armando Monteiro | PTB | 36,0 |
| Dani Portela | PSOL | 5,0 |
| Júlio Lóssio | REDE | 4,7 |
| Maurício Rands | PROS | 3,4 |
| Simone Fontana | PSTU | 0,2 |

Paulo Câmara foi reeleito no 1º turno. Os dois primeiros somaram 86,7% dos votos válidos. O **NEC foi de 2,55** e a **razão SF, de 0,14**, o que indica equilíbrio duvergeriano.

### 3. Candidato mais votado por município

![Candidato mais votado por município](mapas_governador_PE_2018/figuras/mapa_final_artigo.png)

Paulo Câmara venceu em 149 dos 185 municípios e Armando Monteiro em 36, sobretudo no Agreste (23 deles). Nenhum outro candidato venceu em algum município. O NEC mediano dos municípios foi de 2,11 e a razão SF mediana, de 0,08.

### 4. Votos por mesorregião

![Votos dos três mais votados por mesorregião](mapas_governador_PE_2018/figuras/mapa_mesorregioes.png)

| Mesorregião | Municípios | Paulo Câmara (%) | Armando Monteiro (%) | Júlio Lóssio (%) | NEC | Razão SF |
|---|---|---|---|---|---|---|
| Metropolitana do Recife | 15 | 47,9 | 32,7 | 5,1 | 2,87 | 0,27 |
| Mata | 43 | 61,5 | 30,4 | 2,9 | 2,12 | 0,09 |
| Agreste | 71 | 48,1 | 44,2 | 3,0 | 2,34 | 0,07 |
| Sertão | 41 | 54,1 | 40,2 | 3,3 | 2,20 | 0,08 |
| São Francisco | 15 | 49,9 | 32,2 | 14,4 | 2,67 | 0,45 |

Paulo Câmara venceu nas cinco mesorregiões, mas o Agreste foi a disputa mais equilibrada, e o São Francisco é o reduto de Júlio Lóssio, ex-prefeito de Petrolina. Em todas as regiões o NEC ficou entre 2,1 e 2,9: as diferenças acompanham redutos pessoais e alianças locais, não uma divisão entre esquerda e direita.

### 5. As dez maiores cidades

![As dez cidades mais populosas](mapas_governador_PE_2018/figuras/mapa_principais_cidades.png)

As dez maiores cidades concentram 46% da população e 57% do PIB do estado. Paulo Câmara venceu em oito delas, mas passou de 50% só no Cabo de Santo Agostinho e em Vitória de Santo Antão. Armando Monteiro venceu em Caruaru e Garanhuns, os centros do Agreste.

### Passo a passo da construção do mapa

![Construção do mapa em seis passos](mapas_governador_PE_2018/figuras/mapa_anatomia_AF.png)

Os seis passos (geometria, paleta padrão, `viridis`, bordas, `theme_void` e legenda) também estão separados em `mapa_A_geometria.png` a `mapa_F_legenda.png`.

## Limitações do trabalho

1. **Escala ideológica nacional.** A escala de Bolognesi, Ribeiro e Codato (2023) mede a percepção sobre os partidos em âmbito nacional e pode não captar as especificidades dos seus diretórios em Pernambuco.
2. **Média simples das coligações.** A média dá o mesmo peso a partidos de tamanhos muito diferentes; uma média ponderada pela bancada ou pelo tempo de TV poderia mudar a distância entre as chapas.
3. **Dados agregados.** Os votos são agregados por município, então não permitem inferências sobre o comportamento individual dos eleitores (risco de falácia ecológica).
4. **Só a dimensão ideológica.** Não medimos a polarização afetiva discutida por Fuks e Marques (2022), que exigiria dados de survey.
5. **Estudo descritivo, não causal.** As relações entre redutos, alianças locais e votação são coerências territoriais, não efeitos causais estimados.
6. **Um único turno e um único ano.** Analisamos apenas o 1º turno de 2018; a comparação com 2014 e 2022 mostraria se o padrão é estável.
7. **Fonte secundária dos dados.** Usamos a cópia pública do TSE mantida pela Base dos Dados e a malha do repositório tbrugz/geodata-br, e não o pacote `geobr`; conferimos os totais estaduais com os divulgados pelo TSE.
8. **Fernando de Noronha fora dos mapas.** O arquipélago entra em todos os cálculos, mas foi omitido dos mapas por uma questão de escala.
9. **Financiamento de campanha fora da análise.** Os dados de financiadores das campanhas não foram incorporados aos indicadores.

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
