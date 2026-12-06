# =============================================================================
# Eleição para Governador de Pernambuco, 2018 (1º turno)
# Indicadores de concentração da competição, posição ideológica das
# coligações e agregação por mesorregião (com mapa)
#
# Saídas (plots/ e tabelas/):
#   plots/mapa_mesorregioes.png             -> cores misturadas de Paulo, Armando e Lóssio e seus % por mesorregião
#   tabelas/tabela_mesorregioes.csv           -> votos, %, NEC e razão SF por mesorregião
#   tabelas/tabela_coligacoes_ideologia.csv   -> composição oficial (TSE) e escores
#   tabelas/indicadores_estado.csv            -> NEC, razão SF e soma dos dois primeiros
#
# Fontes
#   Votos: TSE, resultados por partido e município (cópia pública da Base dos
#          Dados, tabela br_tse_eleicoes.resultados_partido_municipio).
#   Coligações: TSE, tabela de partidos/coligações (Base dos Dados,
#          br_tse_eleicoes.partidos), conferida em 03/12/2026.
#   Mesorregiões: IBGE (Base dos Dados, br_bd_diretorios_brasil.municipio).
#   Malha: IBGE, municípios de PE (GeoJSON do repositório tbrugz/geodata-br).
#   Escala ideológica: Bolognesi, Ribeiro e Codato (2023), Tabela 1.
#
# Pacotes: install.packages(c("sf","tidyverse","viridis"))
# =============================================================================

Sys.setlocale("LC_ALL", "C.UTF-8")
suppressPackageStartupMessages({
  library(sf); library(tidyverse); library(viridis)
})

# Rode a partir da pasta scripts/ (setwd("scripts")); as pastas ficam na raiz.
PASTA_DADOS <- file.path("..", "dados")    # bancos de entrada (tse/, ibge/, malha/)
PASTA_PLOTS <- file.path("..", "plots")    # mapas (.png)
PASTA_TAB   <- file.path("..", "tabelas")  # tabelas de saída (.csv)
for (p in c(PASTA_DADOS, PASTA_PLOTS, PASTA_TAB)) dir.create(p, recursive = TRUE, showWarnings = FALSE)
baixar <- function(url, destino) {
  dir.create(dirname(destino), recursive = TRUE, showWarnings = FALSE)
  if (!file.exists(destino)) download.file(url, destino, mode = "wb", quiet = TRUE)
  destino
}
GCS <- "https://storage.googleapis.com/basedosdados-public/one-click-download/"

# Número efetivo de candidatos (conforme Guarnieri, 2015): 1 / soma(p^2)
nec <- function(v) 1 / sum((v / sum(v))^2)
# Razão SF (Cox, 1997; Guarnieri, 2015): votos do 3º / votos do 2º colocado
razao_sf <- function(v) { v <- sort(v, decreasing = TRUE); v[3] / v[2] }

# --------------------------------------------------------------------------
# 1. Votos por município (votos nominais = votos válidos para governador)
# --------------------------------------------------------------------------
votos <- read_csv(baixar(paste0(GCS, "br_tse_eleicoes/resultados_partido_municipio/",
                                "resultados_partido_municipio_bdpro.csv.gz"),
                         file.path(PASTA_DADOS, "tse", "resultados_partido_municipio.csv.gz")),
                  col_types = cols(.default = "c"),
                  col_select = c(ano, turno, sigla_uf, id_municipio, cargo,
                                 sigla_partido, votos_nominais)) |>
  filter(ano == "2018", turno == "1", sigla_uf == "PE", cargo == "governador") |>
  transmute(id_municipio, partido = sigla_partido, votos = as.numeric(votos_nominais)) |>
  group_by(id_municipio, partido) |> summarise(votos = sum(votos), .groups = "drop")

# --------------------------------------------------------------------------
# 2. Indicadores estaduais
# --------------------------------------------------------------------------
estado <- votos |> group_by(partido) |> summarise(votos = sum(votos)) |>
  arrange(desc(votos)) |> mutate(pct = 100 * votos / sum(votos))
indicadores <- tibble(
  nec = nec(estado$votos),
  razao_sf = razao_sf(estado$votos),
  soma_dois_primeiros = sum(estado$pct[1:2]),
  margem_1_2 = estado$pct[1] - estado$pct[2]
)
print(estado); print(indicadores)
write_csv(indicadores, file.path(PASTA_TAB, "indicadores_estado.csv"))

# NEC e razão SF por município (distribuição)
por_mun <- votos |> group_by(id_municipio) |>
  summarise(nec = nec(votos), razao_sf = razao_sf(votos), .groups = "drop")
print(summary(por_mun))

# --------------------------------------------------------------------------
# 3. Coligações (composição oficial do TSE) e escala ideológica
# --------------------------------------------------------------------------
escala <- tribble(~partido, ~nota,
  "PSTU",0.51, "PCO",0.61, "PCB",0.91, "PSOL",1.28, "PC do B",1.92, "PT",2.97,
  "PDT",3.92, "PSB",4.05, "REDE",4.77, "PPS",4.92, "PV",5.29, "PTB",6.10,
  "AVANTE",6.32, "SOLIDARIEDADE",6.50, "PMN",6.88, "PMB",6.90, "PHS",6.96,
  "MDB",7.01, "PSD",7.09, "PSDB",7.11, "PODE",7.24, "PPL",7.27, "PRTB",7.45,
  "PROS",7.47, "PRP",7.59, "PRB",7.78, "PR",7.78, "PTC",7.86, "DC",8.11,
  "PSL",8.11, "PP",8.20, "PSC",8.33, "PATRIOTA",8.55, "DEM",8.57)

partidos_tse <- read_csv(baixar(paste0(GCS, "br_tse_eleicoes/partidos/partidos_bdpro.csv.gz"),
                                file.path(PASTA_DADOS, "tse", "partidos.csv.gz")),
                         col_types = cols(.default = "c")) |>
  filter(ano == "2018", sigla_uf == "PE", cargo == "governador") |>
  distinct(composicao_coligacao, nome_coligacao)

cabeca <- c(PSB = "Paulo Câmara", PTB = "Armando Monteiro", PSOL = "Dani Portela",
            REDE = "Júlio Lóssio", PROS = "Maurício Rands", PSTU = "Simone Fontana")
coligacoes <- partidos_tse |>
  mutate(partido = str_split(composicao_coligacao, " / ")) |> unnest(partido) |>
  mutate(cabeca_chapa = str_split_i(composicao_coligacao, " / ", 1)) |>
  filter(cabeca_chapa %in% names(cabeca)) |>
  left_join(escala, by = "partido")
stopifnot(!anyNA(coligacoes$nota))

ideologia <- coligacoes |>
  group_by(cabeca_chapa, nome_coligacao) |>
  summarise(candidato = cabeca[first(cabeca_chapa)],
            n_partidos = n(),
            composicao = paste(partido, collapse = ", "),
            nota_cabeca = nota[partido == first(cabeca_chapa)],
            media_simples = mean(nota), desvio = sd(nota),
            minimo = min(nota), maximo = max(nota), .groups = "drop") |>
  arrange(nota_cabeca)
print(ideologia, width = Inf)
write_csv(ideologia, file.path(PASTA_TAB, "tabela_coligacoes_ideologia.csv"))

d <- ideologia |> filter(cabeca_chapa %in% c("PSB", "PTB"))
cat(sprintf("Distância PSB x PTB (cabeças): %.2f | (médias das coligações): %.2f\n",
            abs(diff(d$nota_cabeca)), abs(diff(d$media_simples))))

# --------------------------------------------------------------------------
# 4. Agregação por mesorregião (IBGE)
# --------------------------------------------------------------------------
meso <- read_csv(baixar(paste0(GCS, "br_bd_diretorios_brasil/municipio/municipio.csv.gz"),
                        file.path(PASTA_DADOS, "ibge", "municipio.csv.gz")),
                 col_types = cols(.default = "c"),
                 col_select = c(id_municipio, sigla_uf, nome_mesorregiao)) |>
  filter(sigla_uf == "PE") |>
  mutate(mesorregiao = str_remove(nome_mesorregiao, " Pernambucano| Pernambucana"),
         mesorregiao = recode(mesorregiao, "Metropolitana de Recife" = "Metropolitana do Recife"))

tab_meso <- votos |> left_join(meso, by = "id_municipio") |>
  group_by(mesorregiao, partido) |> summarise(votos = sum(votos), .groups = "drop_last") |>
  mutate(pct = 100 * votos / sum(votos),
         nec = nec(votos), razao_sf = razao_sf(votos), validos = sum(votos)) |>
  ungroup()
largura <- tab_meso |>
  select(mesorregiao, validos, nec, razao_sf, partido, pct) |>
  pivot_wider(names_from = partido, values_from = pct) |>
  left_join(votos |> left_join(meso, by = "id_municipio") |> count(mesorregiao, name = "municipios") |>
              mutate(municipios = municipios / n_distinct(votos$partido)), by = "mesorregiao") |>
  relocate(municipios, .after = mesorregiao) |> arrange(desc(validos))
print(largura, width = Inf)
write_csv(largura, file.path(PASTA_TAB, "tabela_mesorregioes.csv"))

# --------------------------------------------------------------------------
# 5. Mapa por mesorregião (Fernando de Noronha omitido por escala)
# --------------------------------------------------------------------------
malha <- st_read(baixar(
  "https://raw.githubusercontent.com/tbrugz/geodata-br/master/geojson/geojs-26-mun.json",
  file.path(PASTA_DADOS, "malha", "malha_pe_municipios.json")), quiet = TRUE) |>
  transmute(id_municipio = as.character(id)) |>
  filter(id_municipio != "2605459") |>
  left_join(meso, by = "id_municipio")
sf_use_s2(FALSE)
malha <- st_make_valid(malha)
malha_meso <- malha |> group_by(mesorregiao) |> summarise(.groups = "drop")

# Cor de cada mesorregião = mistura das cores dos três candidatos mais fortes,
# ponderada pela votação de cada um: amarelo = Paulo Câmara (PSB), verde = Armando
# Monteiro (PTB), azul = Júlio Lóssio (REDE). Quanto mais um candidato pesou na
# região, mais a cor puxa para a dele. A mistura é feita no espaço de cor CIELAB,
# com pesos iguais ao % de votos elevado a CONTRASTE.
CONTRASTE <- 2  # 1 = mistura proporcional simples; valores maiores realçam o mais votado
CORES_CAND <- c(PSB = "#F2C200", PTB = "#1A9850", REDE = "#2C7BB6")
misturar <- function(pesos) {
  lab <- convertColor(t(col2rgb(CORES_CAND[names(pesos)]) / 255), from = "sRGB", to = "Lab")
  pesos <- pesos^CONTRASTE  # realça o candidato dominante na mistura
  rgb(convertColor(matrix(colSums(lab * pesos / sum(pesos)), 1), from = "Lab", to = "sRGB"))
}
dois <- tab_meso |> filter(partido %in% c("PSB", "PTB", "REDE")) |>
  select(mesorregiao, partido, pct) |>
  pivot_wider(names_from = partido, values_from = pct) |>
  rowwise() |> mutate(cor = misturar(c(PSB = PSB, PTB = PTB, REDE = REDE))) |> ungroup()
pct_br <- function(x) paste0(trimws(format(round(x, 1), nsmall = 1, decimal.mark = ",")), "%")
# Outros candidatos com votação elevada (10% ou mais) na mesorregião entram no rótulo
LIMIAR_OUTROS <- 10
outros <- tab_meso |> filter(!partido %in% c("PSB", "PTB", "REDE"), pct >= LIMIAR_OUTROS) |>
  mutate(linha = paste0(cabeca[partido], ": ", pct_br(pct))) |>
  group_by(mesorregiao) |> summarise(outros = paste(linha, collapse = "\n"))
dois <- dois |> left_join(outros, by = "mesorregiao")
mapa <- malha_meso |> left_join(dois, by = "mesorregiao")
rotulos <- suppressWarnings(st_point_on_surface(mapa)) |>
  mutate(x = st_coordinates(geometry)[, 1], y = st_coordinates(geometry)[, 2],
         txt = paste0(str_replace(mesorregiao, "Metropolitana do", "Metropolitana\ndo"), "\n",
                      "Paulo Câmara: ", pct_br(PSB), "\n",
                      "Armando Monteiro: ", pct_br(PTB), "\n",
                      "Júlio Lóssio: ", pct_br(REDE),
                      if_else(is.na(outros), "", paste0("\n", outros))),
         # posições manuais para as mesorregiões litorâneas não se sobreporem
         x = case_when(mesorregiao == "Metropolitana do Recife" ~ -34.3,
                       mesorregiao == "Mata" ~ -35.1, .default = x),
         y = case_when(mesorregiao == "Metropolitana do Recife" ~ -7.95,
                       mesorregiao == "Mata" ~ -9.2, .default = y))

legenda <- tibble(cand = factor(c("Paulo Câmara (PSB)", "Armando Monteiro (PTB)", "Júlio Lóssio (REDE)"),
                                c("Paulo Câmara (PSB)", "Armando Monteiro (PTB)", "Júlio Lóssio (REDE)")),
                  x = -38, y = -8.5)
g <- ggplot(mapa) +
  geom_sf(aes(geometry = geometry), fill = mapa$cor, colour = "white", linewidth = 0.8) +
  geom_sf(data = malha, fill = NA, colour = "white", linewidth = 0.05, alpha = 0.4) +
  # camada invisível só para gerar a legenda das três cores
  geom_point(data = legenda, aes(x, y, colour = cand), size = 0, alpha = 0) +
  geom_label(data = rotulos, aes(x, y, label = txt), size = 2.5, lineheight = 0.9,
             label.size = 0, fill = alpha("white", 0.85)) +
  coord_sf(xlim = c(-41.4, -33.75), ylim = c(-9.6, -7.25), expand = FALSE) +
  scale_colour_manual(name = "A cor de cada mesorregião mistura as cores dos três candidatos, puxando para quem teve mais votos:",
                      values = setNames(CORES_CAND, levels(legenda$cand))) +
  guides(colour = guide_legend(title.position = "top", title.hjust = 0.5,
                               override.aes = list(size = 6, alpha = 1, shape = 15))) +
  labs(title = "Governador de Pernambuco, 2018 (1º turno)",
       subtitle = "Percentual de votos válidos dos três candidatos mais votados por mesorregião",
       caption = paste("Fonte: TSE (resultados do 1º turno, 2018); IBGE (mesorregiões e malha municipal).",
                       "Fernando de Noronha (Metropolitana do Recife) incluído nos totais e omitido do mapa por escala.",
                       sep = "\n")) +
  theme_void(base_size = 10) +
  theme(legend.position = "bottom",
        plot.title = element_text(face = "bold"),
        plot.caption = element_text(hjust = 0, colour = "grey30", size = 7),
        plot.margin = margin(10, 10, 10, 10),
        plot.background = element_rect(fill = "white", colour = NA))
ggsave(file.path(PASTA_PLOTS, "mapa_mesorregioes.png"), g, width = 10, height = 5, dpi = 300)
