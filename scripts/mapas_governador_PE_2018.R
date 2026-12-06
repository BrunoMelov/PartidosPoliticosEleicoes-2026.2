# =============================================================================
# Eleição para Governador de Pernambuco, 2018 (1º turno)
# Mapas do candidato mais votado por município, colorido pelo espectro
# ideológico do partido (Bolognesi, Ribeiro e Codato, 2023)
#
# Saídas:
#   plots/passo_a_passo/mapa_A_geometria.png ... mapa_F_legenda.png -> os 6 passos, separados
#   plots/passo_a_passo/mapa_anatomia_AF.png    -> os 6 passos num só painel
#   plots/mapa_final_artigo.png                 -> mapa do artigo
#   plots/mapa_principais_cidades.png           -> enfoque nas 10 maiores cidades
#   tabelas/tabela_municipios.csv               -> base usada nos mapas
#
# Fontes dos dados
#   Votos: TSE, resultados por partido e município (cópia pública da Base dos
#          Dados, basedosdados.org, tabela br_tse_eleicoes.resultados_partido_municipio).
#          Para governador, partido = candidato. Opcional: use o arquivo oficial
#          do TSE "votacao_candidato_munzona_2018_PE.csv" (ver ARQUIVO_TSE abaixo).
#   Malha: IBGE, municípios de PE (GeoJSON do repositório tbrugz/geodata-br).
#   População e PIB 2018: IBGE (estimativas populacionais e PIB dos municípios,
#          cópias públicas da Base dos Dados).
#
# Pacotes: install.packages(c("sf","ggplot2","dplyr","readr","ggrepel",
#                             "patchwork","scales","stringr"))
# =============================================================================

suppressPackageStartupMessages({
  library(sf); library(ggplot2); library(dplyr); library(readr)
  library(ggrepel); library(patchwork); library(scales); library(stringr)
})

# --------------------------------------------------------------------------
# 0. Configuração
# --------------------------------------------------------------------------
# Rode a partir da pasta scripts/ (setwd("scripts")); as pastas ficam na raiz.
PASTA_DADOS <- file.path("..", "dados")    # bancos de entrada (tse/, ibge/, malha/)
PASTA_PLOTS <- file.path("..", "plots")    # mapas (.png)
PASTA_TAB   <- file.path("..", "tabelas")  # tabelas de saída (.csv)
for (p in c(PASTA_DADOS, PASTA_PLOTS, PASTA_TAB)) dir.create(p, recursive = TRUE, showWarnings = FALSE)

# Se tiver o arquivo do TSE (descompactado), informe o caminho aqui, ex.:
# ARQUIVO_TSE <- "C:/Users/voce/Downloads/votacao_candidato_munzona_2018_PE.csv"
ARQUIVO_TSE <- NULL

DPI <- 300
FONTE <- "Fonte: TSE (resultados do 1º turno, 2018); IBGE (malha municipal). Classificação ideológica: Bolognesi, Ribeiro e Codato (2023).\nFernando de Noronha (PSB) omitido do mapa por escala."

baixar <- function(url, destino) {
  dir.create(dirname(destino), recursive = TRUE, showWarnings = FALSE)
  if (!file.exists(destino)) download.file(url, destino, mode = "wb", quiet = TRUE)
  destino
}
GCS <- "https://storage.googleapis.com/basedosdados-public/one-click-download/"

# --------------------------------------------------------------------------
# 1. Votos por município (governador, 1º turno, PE)
# --------------------------------------------------------------------------
if (is.null(ARQUIVO_TSE)) {
  arq <- baixar(paste0(GCS, "br_tse_eleicoes/resultados_partido_municipio/",
                       "resultados_partido_municipio_bdpro.csv.gz"),
                file.path(PASTA_DADOS, "tse", "resultados_partido_municipio.csv.gz"))
  votos <- read_csv(arq, col_types = cols(.default = "c"),
                    col_select = c(ano, turno, sigla_uf, id_municipio, cargo,
                                   sigla_partido, votos_nominais)) |>
    filter(ano == "2018", turno == "1", sigla_uf == "PE", cargo == "governador") |>
    transmute(id_municipio, partido = sigla_partido,
              votos = as.numeric(votos_nominais))
} else {
  # Arquivo oficial do TSE: latin1, separado por ";"
  corresp <- read_csv(baixar(
    "https://raw.githubusercontent.com/betafcc/Municipios-Brasileiros-TSE/master/municipios_brasileiros_tse.csv",
    file.path(PASTA_DADOS, "tse", "correspondencia_tse_ibge.csv")),
    col_types = cols(.default = "c"))
  votos <- read_delim(ARQUIVO_TSE, delim = ";", locale = locale(encoding = "latin1"),
                      col_types = cols(.default = "c")) |>
    filter(SG_UF == "PE", DS_CARGO == "Governador", NR_TURNO == "1") |>
    transmute(codigo_tse = str_remove(CD_MUNICIPIO, "^0+"), partido = SG_PARTIDO,
              votos = as.numeric(QT_VOTOS_NOMINAIS)) |>
    left_join(corresp |> select(codigo_tse, id_municipio = codigo_ibge), by = "codigo_tse") |>
    select(id_municipio, partido, votos)
}
votos <- votos |> group_by(id_municipio, partido) |>
  summarise(votos = sum(votos), .groups = "drop")

# Conferência dos totais estaduais (comparar com o TSE / Tabela 1 do trabalho)
totais <- votos |> group_by(partido) |> summarise(votos = sum(votos)) |>
  mutate(pct = round(100 * votos / sum(votos), 2)) |> arrange(desc(votos))
print(totais)

# --------------------------------------------------------------------------
# 2. Candidatos e espectro ideológico (Bolognesi, Ribeiro e Codato, 2023)
#    Faixas: 0-1,5 extrema esquerda; 1,51-3 esquerda; 3,01-4,49 centro-esquerda;
#    4,5-5,5 centro; 5,51-7 centro-direita; 7,01-8,5 direita; 8,51-10 extrema direita
#    Cores: viridis, do mais votado (amarelo) ao menos votado (roxo)
# --------------------------------------------------------------------------
candidatos <- tribble(
  ~partido, ~candidato,          ~nota, ~espectro,           ~cor,
  "PSB",    "Paulo Câmara",       4.05, "Centro-esquerda",   "#FDE725",
  "PTB",    "Armando Monteiro",   6.10, "Centro-direita",    "#7AD151",
  "PSOL",   "Dani Portela",       1.28, "Extrema esquerda",  "#22A884",
  "REDE",   "Júlio Lóssio",       4.77, "Centro",            "#2A788E",
  "PROS",   "Maurício Rands",     7.47, "Direita",           "#414487",
  "PSTU",   "Simone Fontana",     0.51, "Extrema esquerda",  "#440154"
) |>
  mutate(rotulo = sprintf("%s (%s): %s", candidato, partido, espectro),
         rotulo = factor(rotulo, levels = rotulo))
cores <- setNames(candidatos$cor, candidatos$rotulo)

# Mais votado em cada município
vencedor <- votos |> group_by(id_municipio) |>
  mutate(total = sum(votos), pct = votos / total) |>
  slice_max(votos, n = 1, with_ties = FALSE) |> ungroup() |>
  left_join(candidatos, by = "partido") |>
  select(id_municipio, partido, rotulo, espectro, pct_vencedor = pct, total)

# --------------------------------------------------------------------------
# 3. Malha municipal (sem Fernando de Noronha, 2605459, por escala)
# --------------------------------------------------------------------------
malha <- st_read(baixar(
  "https://raw.githubusercontent.com/tbrugz/geodata-br/master/geojson/geojs-26-mun.json",
  file.path(PASTA_DADOS, "malha", "malha_pe_municipios.json")), quiet = TRUE) |>
  transmute(id_municipio = as.character(id), municipio = name)

mapa <- malha |> left_join(vencedor, by = "id_municipio") |>
  filter(id_municipio != "2605459")
stopifnot(!any(is.na(mapa$rotulo)))

# --------------------------------------------------------------------------
# 4. Os seis passos (A–F), cada um salvo separadamente
# --------------------------------------------------------------------------
tema_titulo <- theme(plot.title = element_text(face = "bold", size = 12))
salvar <- function(p, nome, w = 7, h = 3.6) {
  arq <- file.path(PASTA_PLOTS, nome)
  dir.create(dirname(arq), recursive = TRUE, showWarnings = FALSE)
  ggsave(arq, p, width = w, height = h, dpi = DPI, bg = "white")
}

pA <- ggplot(mapa) + geom_sf(fill = "grey80", colour = "grey30", linewidth = 0.2) +
  labs(title = "A. Dados + geom_sf(): só a geometria") +
  theme_minimal() + tema_titulo

pB <- ggplot(mapa) + geom_sf(aes(fill = rotulo), colour = "grey30", linewidth = 0.2) +
  labs(title = "B. + aes(fill = candidato): paleta padrão") +
  theme(legend.position = "none") + tema_titulo

pC <- ggplot(mapa) + geom_sf(aes(fill = rotulo), colour = "grey30", linewidth = 0.2) +
  scale_fill_manual(values = cores, drop = FALSE) +
  labs(title = "C. + scale_fill_manual(): viridis fixo") +
  theme(legend.position = "none") + tema_titulo

pD <- ggplot(mapa) + geom_sf(aes(fill = rotulo), colour = "white", linewidth = 0.15) +
  scale_fill_manual(values = cores, drop = FALSE) +
  labs(title = "D. + colour e linewidth: bordas") +
  theme(legend.position = "none") + tema_titulo

pE <- pD + labs(title = "E. + theme_void(): sem eixos nem fundo") +
  theme_void() + theme(legend.position = "none") + tema_titulo

pF_base <- ggplot(mapa) + geom_sf(aes(fill = rotulo), colour = "white", linewidth = 0.15) +
  scale_fill_manual(values = cores, drop = FALSE, name = "Candidato mais votado") +
  guides(fill = guide_legend(ncol = 2, title.position = "top",
                             override.aes = list(colour = NA))) +
  theme_void() +
  theme(legend.position = "bottom", legend.title = element_text(face = "bold", size = 9),
        legend.text = element_text(size = 8), legend.key.size = unit(0.45, "cm")) +
  tema_titulo
pF <- pF_base + labs(title = "F. + legenda: theme() e guides()")

salvar(pA, "passo_a_passo/mapa_A_geometria.png")
salvar(pB, "passo_a_passo/mapa_B_paleta_padrao.png")
salvar(pC, "passo_a_passo/mapa_C_viridis.png")
salvar(pD, "passo_a_passo/mapa_D_bordas.png")
salvar(pE, "passo_a_passo/mapa_E_theme_void.png")
salvar(pF, "passo_a_passo/mapa_F_legenda.png", h = 4.6)

# Painel único com os seis passos (como no modelo)
anatomia <- (pA + pB) / (pC + pD) / (pE + pF)
salvar(anatomia, "passo_a_passo/mapa_anatomia_AF.png", w = 14, h = 12)

# Versão final para o artigo (mapa F com título e fonte)
pFinal <- pF_base +
  labs(title = "Candidato mais votado por município: Governador de Pernambuco, 2018 (1º turno)",
       subtitle = sprintf("Paulo Câmara (PSB) venceu em %d municípios e Armando Monteiro (PTB) em %d",
                          sum(vencedor$partido == "PSB"), sum(vencedor$partido == "PTB")),
       caption = FONTE) +
  theme(plot.caption = element_text(hjust = 0, size = 7, colour = "grey30"),
        plot.subtitle = element_text(size = 9, colour = "grey20"))
salvar(pFinal, "mapa_final_artigo.png", w = 8, h = 5.2)

# --------------------------------------------------------------------------
# 5. Enfoque nas principais cidades (população e PIB de 2018)
# --------------------------------------------------------------------------
pop <- read_csv(baixar(paste0(GCS, "br_ibge_populacao/municipio/municipio.csv.gz"),
                       file.path(PASTA_DADOS, "ibge", "populacao_municipio.csv.gz")),
                col_types = cols(.default = "c")) |>
  filter(ano == "2018", sigla_uf == "PE") |>
  transmute(id_municipio, populacao = as.numeric(populacao))
pib <- read_csv(baixar(paste0(GCS, "br_ibge_pib/municipio/municipio.csv.gz"),
                       file.path(PASTA_DADOS, "ibge", "pib_municipio.csv.gz")),
                col_types = cols(.default = "c")) |>
  filter(ano == "2018", str_starts(id_municipio, "26")) |>
  transmute(id_municipio, pib = as.numeric(pib))

N_CIDADES <- 10
cidades <- mapa |> left_join(pop, by = "id_municipio") |> left_join(pib, by = "id_municipio") |>
  slice_max(populacao, n = N_CIDADES)
pontos <- suppressWarnings(st_point_on_surface(cidades)) |>
  mutate(x = st_coordinates(geometry)[, 1], y = st_coordinates(geometry)[, 2])

# Recorte de detalhe: Região Metropolitana do Recife e entorno
caixa <- st_bbox(c(xmin = -35.45, ymin = -8.45, xmax = -34.80, ymax = -7.75), crs = st_crs(mapa))
dentro <- with(pontos, x >= caixa["xmin"] & x <= caixa["xmax"] & y >= caixa["ymin"] & y <= caixa["ymax"])

camada_base <- function() list(
  geom_sf(data = mapa, aes(fill = rotulo), colour = "white", linewidth = 0.12, alpha = 0.5),
  geom_sf(data = cidades, aes(fill = rotulo), colour = "grey15", linewidth = 0.35),
  scale_fill_manual(values = cores, drop = FALSE, name = "Candidato mais votado"))
rotulos <- function(df, tam) list(
  geom_point(data = df, aes(x, y), size = 1.1, colour = "grey10"),
  geom_label_repel(data = df, aes(x, y, label = municipio), size = tam,
                   min.segment.length = 0, box.padding = 0.6, max.overlaps = Inf,
                   seed = 42, segment.colour = "grey30", segment.size = 0.3,
                   label.size = 0, fill = alpha("white", 0.85), label.padding = 0.15))

pMapaCid <- ggplot() + camada_base() +
  annotate("rect", xmin = caixa["xmin"], xmax = caixa["xmax"], ymin = caixa["ymin"],
           ymax = caixa["ymax"], fill = NA, colour = "grey15", linewidth = 0.4, linetype = "dashed") +
  annotate("text", x = caixa["xmin"], y = caixa["ymax"] + 0.08, hjust = 0, size = 2.7,
           label = "Detalhe abaixo", fontface = "italic") +
  rotulos(pontos[!dentro, ], 3) +
  guides(fill = guide_legend(ncol = 2, title.position = "top")) +
  labs(title = "Pernambuco") +
  theme_void() +
  theme(legend.position = "bottom", legend.title = element_text(face = "bold", size = 9),
        legend.text = element_text(size = 8), legend.key.size = unit(0.4, "cm"),
        plot.title = element_text(face = "bold", size = 10))

pZoom <- ggplot() + camada_base() + rotulos(pontos[dentro, ], 2.8) +
  coord_sf(xlim = caixa[c("xmin", "xmax")], ylim = caixa[c("ymin", "ymax")], expand = FALSE) +
  labs(title = "Detalhe: Região Metropolitana do Recife e Vitória de Santo Antão") +
  theme_void() +
  theme(legend.position = "none", plot.title = element_text(face = "bold", size = 10),
        panel.border = element_rect(fill = NA, colour = "grey15", linetype = "dashed"))

# Barras: distribuição dos votos válidos nas 10 maiores cidades
ordem <- cidades |> st_drop_geometry() |> arrange(populacao) |>
  mutate(eixo = sprintf("%s\n%s hab. · PIB R$ %s bi", municipio,
                        number(populacao, big.mark = ".", decimal.mark = ","),
                        number(pib / 1e9, accuracy = 0.1, decimal.mark = ",")))
barras <- votos |> filter(id_municipio %in% ordem$id_municipio) |>
  group_by(id_municipio) |> mutate(pct = votos / sum(votos)) |> ungroup() |>
  left_join(candidatos |> select(partido, rotulo), by = "partido") |>
  left_join(ordem |> select(id_municipio, eixo), by = "id_municipio") |>
  mutate(eixo = factor(eixo, levels = ordem$eixo),
         rotulo = factor(rotulo, levels = rev(levels(candidatos$rotulo))))

pBarras <- ggplot(barras, aes(x = pct, y = eixo, fill = rotulo)) +
  geom_col(width = 0.72, colour = "white", linewidth = 0.2) +
  geom_text(data = barras |> filter(pct >= 0.08),
            aes(label = percent(pct, accuracy = 1)), position = position_stack(vjust = 0.5),
            size = 2.6, colour = "grey10") +
  geom_vline(xintercept = 0.5, linetype = "dashed", linewidth = 0.3, colour = "grey30") +
  scale_x_continuous(labels = percent, expand = c(0, 0)) +
  scale_fill_manual(values = cores, guide = "none") +
  labs(x = "% dos votos válidos para governador", y = NULL) +
  theme_minimal(base_size = 9) +
  theme(panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
        axis.text.y = element_text(size = 7.5, lineheight = 0.9))

soma <- list(pop = sum(cidades$populacao) / sum(pop$populacao),
             pib = sum(cidades$pib) / sum(pib$pib))
pCidades <- pMapaCid + pZoom + pBarras +
  plot_layout(design = "AA\nBC", widths = c(1, 1.15), heights = c(1.1, 1)) +
  plot_annotation(
    title = "As 10 cidades mais populosas de Pernambuco na eleição para governador de 2018",
    subtitle = sprintf("Juntas concentram %s da população e %s do PIB do estado (IBGE, 2018). Municípios em destaque no mapa; demais esmaecidos.",
                       percent(soma$pop, accuracy = 1), percent(soma$pib, accuracy = 1)),
    caption = paste0(FONTE, "\nPopulação: estimativas IBGE 2018. PIB: PIB dos Municípios, IBGE 2018 (valores correntes)."),
    theme = theme(plot.title = element_text(face = "bold", size = 12),
                  plot.subtitle = element_text(size = 9, colour = "grey20"),
                  plot.caption = element_text(hjust = 0, size = 7, colour = "grey30")))
salvar(pCidades, "mapa_principais_cidades.png", w = 12, h = 10.5)

# --------------------------------------------------------------------------
# 6. Tabela de apoio
# --------------------------------------------------------------------------
tabela <- mapa |> st_drop_geometry() |>
  left_join(pop, by = "id_municipio") |> left_join(pib, by = "id_municipio") |>
  left_join(votos |> tidyr::pivot_wider(names_from = partido, values_from = votos,
                                        values_fill = 0), by = "id_municipio") |>
  select(-rotulo) |> arrange(desc(populacao))
write_csv(tabela, file.path(PASTA_TAB, "tabela_municipios.csv"))
message("Pronto. Mapas em: ", normalizePath(PASTA_PLOTS), " | tabelas em: ", normalizePath(PASTA_TAB))
