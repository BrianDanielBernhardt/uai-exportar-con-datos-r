# ========================================================================
# CASO 1 - AGRUPAMIENTO NO SUPERVISADO: K-MEANS
# Ejecutar: source('R/04_clustering_banco_mundial.R')
# Objetivo: agrupar paises por similitud, NO ordenar su atractivo comercial.
# ========================================================================
source("R/00_utilidades.R", encoding = "UTF-8")

bm <- read_csv("data/banco_mundial_2023.csv", show_col_types = FALSE)

preparados <- bm %>%
  filter(!is.na(pib_per_capita_usd), pib_per_capita_usd > 0,
                !is.na(poblacion), poblacion > 0,
                !is.na(importaciones_pib_pct),
                !is.na(usuarios_internet_pct)) %>%
  mutate(log_pib_pc = log10(pib_per_capita_usd),
                log_poblacion = log10(poblacion),
                iso2c = countrycode(iso3c, origin = "iso3c", destination = "iso2c"))


variables_cluster <- c("log_pib_pc", "log_poblacion",
                       "importaciones_pib_pct", "usuarios_internet_pct")
X <- as.matrix(preparados[, variables_cluster])
X_esc <- scale(X)

set.seed(2026)
valores_k <- 2:8
wss <- sapply(valores_k, function(k) {
  kmeans(X_esc, centers = k, nstart = 30, iter.max = 100)$tot.withinss
})
metodo_codo <- data.frame(k = valores_k, wss = wss)
print(metodo_codo)
g7 <- ggplot(metodo_codo, aes(x = k, y = wss)) +
  geom_line(color = "#1B6688", linewidth = 0.9) +
  geom_point(color = "#1B6688", size = 3) +
  scale_x_continuous(breaks = valores_k) +
  labs(title = "Metodo del codo para K-means",
                subtitle = "Menor variabilidad interna no siempre implica mejor interpretacion",
                x = "Cantidad de grupos (k)", y = "Suma de cuadrados intragrupo") +
  theme_minimal(base_size = 13)
guardar_figura(g7, "bm_07_metodo_codo.png")

set.seed(2026)
modelo <- kmeans(X_esc, centers = 3, nstart = 50, iter.max = 100)
preparados$grupo <- factor(modelo$cluster, labels = paste("Grupo", 1:3))

print(table(preparados$grupo))

pca <- prcomp(X_esc, center = FALSE, scale. = FALSE)
coordenadas <- data.frame(
  pc1 = pca$x[, 1], pc2 = pca$x[, 2],
  grupo = preparados$grupo, country = preparados$country, iso2c = preparados$iso2c
)
variancia <- 100 * pca$sdev^2 / sum(pca$sdev^2)
seleccion <- c("Argentina", "Brazil", "Chile", "Mexico", "Germany",
               "Italy", "China", "India", "United States")

# GRAFICO 8: PCA simple con grupos
g8 <- ggplot(coordenadas, aes(x = pc1, y = pc2, color = grupo)) +
  geom_point(size = 2.6, alpha = 0.78) +
  geom_text(
    data = filter(coordenadas, country %in% seleccion),
    aes(label = country), vjust = -0.7, size = 3, check_overlap = TRUE,
    show.legend = FALSE
  ) +
  labs(title = "Grupos de paises: K-means (k = 3)",
                subtitle = "PCA utilizada para visualizacion, no para ajustar K-means",
                x = sprintf("Componente 1 (%.1f%% de variacion)", variancia[1]),
                y = sprintf("Componente 2 (%.1f%% de variacion)", variancia[2]),
                color = "Grupo") +
  theme_minimal(base_size = 13)
guardar_figura(g8, "bm_08_clusters_pca.png")

# GRAFICO 9: perfiles de clusters
# La matriz de centros contiene las medias estandarizadas por grupo.
centros <- as.data.frame(modelo$centers)
centros$grupo <- paste("Grupo", 1:3)

# Creamos una tabla sencilla para el heatmap (4 variables x 3 grupos).
perfiles <- data.frame(
  grupo = rep(centros$grupo, times = 4),
  variable = rep(c("PIB por habitante (log)", "Poblacion (log)",
                   "Importaciones (% PIB)", "Usuarios de internet (%)"), each = 3),
  valor = c(centros$log_pib_pc, centros$log_poblacion,
            centros$importaciones_pib_pct, centros$usuarios_internet_pct)
)

g9 <- ggplot(perfiles,
  aes(x = grupo, y = variable, fill = valor)) +
  geom_tile(color = "white", linewidth = 1) +
  geom_text(aes(label = sprintf("%+.2f", valor)), size = 4) +
  scale_fill_gradient2(low = "#B2182B", mid = "#FFFFFF",
                                 high = "#2166AC", midpoint = 0) +
  labs(title = "Perfil economico de cada grupo",
                subtitle = "Promedios estandarizados (z-scores); no son rankings",
                x = NULL, y = NULL, fill = "Valor z") +
  theme_minimal(base_size = 12)
guardar_figura(g9, "bm_09_perfiles_clusters.png")

# GRAFICO 11: mapa de clusters
mapa_base <- preparar_mapa_mundial()
mapa_clusters <- left_join(
  mapa_base,
  preparados %>% select(iso3c, grupo),
  by = "iso3c"
)

g11 <- ggplot(mapa_clusters,
  aes(x = long, y = lat, group = group, fill = grupo)) +
  geom_polygon(color = "#FFFFFF", linewidth = 0.14) +
  coord_quickmap() +
  scale_fill_manual(
    values = c("Grupo 1" = "#E8AC2B", "Grupo 2" = "#24878C",
               "Grupo 3" = "#735EAA"),
    na.value = "#DCE1E6", drop = FALSE, name = "Segmento") +
  labs(
    title = "Segmentacion de paises mediante K-means (k = 3)",
    subtitle = "4 indicadores estandarizados (2023) | geografia solo para visualizar",
    caption = "Fuente: Banco Mundial (WDI). Gris = pais sin cluster / sin correspondencia cartografica.") +
  theme_void(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "#F7F9FB", color = NA),
    panel.background = element_rect(fill = "#F7F9FB", color = NA),
    legend.position = "bottom",
    legend.key.size = grid::unit(0.5, "cm"),
    plot.title = element_text(face = "bold", size = 17),
    plot.subtitle = element_text(color = "#44505F"),
    plot.caption = element_text(color = "#6A737F", size = 9),
    plot.margin = margin(8, 15, 8, 15))
guardar_figura(g11, "bm_11_mapa_clusters.png", ancho = 13, alto = 7)

# GRAFICO 12: biplot del PCA con cargas de variables
rot <- as.data.frame(pca$rotation[, 1:2])
rot$variable <- rownames(rot)
colnames(rot)[1:2] <- c("pc1", "pc2")
rot$etiqueta <- c(
  log_pib_pc = "PIB pc (log)",
  log_poblacion = "Poblacion (log)",
  importaciones_pib_pct = "Import./PIB",
  usuarios_internet_pct = "Internet (%)"
)[rot$variable]

lim_puntos <- max(abs(c(coordenadas$pc1, coordenadas$pc2)), na.rm = TRUE)
lim_flechas <- max(abs(c(rot$pc1, rot$pc2)), na.rm = TRUE)
mult <- 0.78 * lim_puntos / lim_flechas
rot$pc1 <- rot$pc1 * mult
rot$pc2 <- rot$pc2 * mult

g12 <- ggplot(coordenadas, aes(x = pc1, y = pc2, color = grupo)) +
  geom_hline(yintercept = 0, color = "grey85", linewidth = 0.4) +
  geom_vline(xintercept = 0, color = "grey85", linewidth = 0.4) +
  geom_point(size = 2.2, alpha = 0.70) +
  geom_segment(data = rot,
    aes(x = 0, y = 0, xend = pc1, yend = pc2),
    inherit.aes = FALSE, arrow = grid::arrow(length = grid::unit(0.18, "cm")),
    color = "#333333", linewidth = 0.7) +
  geom_text(data = rot,
    aes(x = pc1, y = pc2, label = etiqueta),
    inherit.aes = FALSE, color = "#222222", size = 3.4, vjust = -0.4, show.legend = FALSE) +
  labs(title = "Biplot del PCA con clusters",
                subtitle = "Puntos = paises | Flechas = direccion e intensidad de las variables",
                x = sprintf("Componente 1 (%.1f%% de variacion)", variancia[1]),
                y = sprintf("Componente 2 (%.1f%% de variacion)", variancia[2]),
                color = "Grupo") +
  theme_minimal(base_size = 13)
guardar_figura(g12, "bm_12_clusters_biplot.png", ancho = 10, alto = 7)

# GRAFICO 13: PCA con etiquetas ISO2 para distinguir paises puntuales
destacados_iso2 <- coordenadas %>%
  filter(!is.na(iso2c), country %in% seleccion)

g13 <- ggplot(coordenadas, aes(x = pc1, y = pc2, color = grupo)) +
  geom_point(size = 2.2, alpha = 0.42) +
  geom_text(
    data = destacados_iso2,
    aes(label = iso2c),
    size = 3.6, fontface = "bold", show.legend = FALSE
  ) +
  labs(title = "Clusters en PCA con etiquetas de pais (ISO2)",
                subtitle = "Se destacan algunos paises de referencia con codigos de dos letras",
                x = sprintf("Componente 1 (%.1f%% de variacion)", variancia[1]),
                y = sprintf("Componente 2 (%.1f%% de variacion)", variancia[2]),
                color = "Grupo") +
  theme_minimal(base_size = 13)
guardar_figura(g13, "bm_13_clusters_iso2.png", ancho = 10, alto = 7)

# Tabla sencilla para interpretar cuantos paises tiene cada grupo:
print(table(preparados$grupo))
