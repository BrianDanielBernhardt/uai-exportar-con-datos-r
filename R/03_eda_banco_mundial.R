# ========================================================================
# CASO 1 - EDA: EXPLORATORY DATA ANALYSIS (ANALISIS EXPLORATORIO)
# Ejecutar: source('R/03_eda_banco_mundial.R')
# Genera exclusivamente imagenes PNG en output/.
# ========================================================================
source("R/00_utilidades.R", encoding = "UTF-8")

bm <- read_csv("data/banco_mundial_2023.csv", show_col_types = FALSE)
variables <- c("pib_per_capita_usd", "poblacion", "crecimiento_pib_pct",
               "importaciones_pib_pct", "importaciones_usd", "usuarios_internet_pct")

# ------------------------------------------------------------------------
# GRAFICO 1: ¿Que porcentaje de paises tiene dato para cada variable?
# Tener datos faltantes no equivale a tener un valor igual a cero.
# ------------------------------------------------------------------------
etiquetas <- c("PIB por habitante", "Poblacion", "Crecimiento del PIB",
               "Importaciones / PIB", "Importaciones totales (USD)",
               "Usuarios de internet")
cobertura <- data.frame(
  variable = etiquetas,
  porcentaje = 100 * colMeans(!is.na(bm[variables]))
)

print(cobertura)

g1 <- ggplot(cobertura,
                       aes(x = reorder(variable, porcentaje), y = porcentaje)) +
  geom_col(fill = "#22577A", width = .72) +
  coord_flip() +
  geom_text(aes(label = paste0(round(porcentaje, 1), "%")),
                     hjust = -0.1, size = 3.7) +
  scale_y_continuous(limits = c(0, 110), breaks = seq(0, 100, 20)) +
  labs(title = "Disponibilidad de indicadores (2023)",
                subtitle = "Proporcion de paises/territorios con datos observados",
                x = NULL, y = "Paises con dato (%)") +
  theme_minimal(base_size = 13)
guardar_figura(g1, "bm_01_disponibilidad.png")

# ------------------------------------------------------------------------
# GRAFICO 2: distribucion del PIB por habitante.
# Escala logaritmica: permite comparar mejor diferencias muy grandes.
# ------------------------------------------------------------------------
datos_pib <- bm %>%
  filter(!is.na(pib_per_capita_usd), pib_per_capita_usd > 0)
g2 <- ggplot(datos_pib, aes(x = pib_per_capita_usd)) +
  geom_histogram(bins = 32, fill = "#3182BD", color = "white") +
  scale_x_log10(labels = formatear_numero) +
  labs(title = "Distribucion del PIB por habitante",
                subtitle = "Escala logaritmica en el eje horizontal | 2023",
                x = "PIB per capita (USD corrientes)", y = "Cantidad de paises") +
  theme_minimal(base_size = 13)
guardar_figura(g2, "bm_02_histograma_pib_pc.png")

# ------------------------------------------------------------------------
# GRAFICO 3: relacion entre ingreso y conectividad digital.
# ------------------------------------------------------------------------
datos_scatter <- bm %>%
  filter(!is.na(pib_per_capita_usd), pib_per_capita_usd > 0,
                !is.na(usuarios_internet_pct))
etiquetas_paises <- c("Argentina", "Brazil", "Chile", "Mexico", "China",
                      "India", "United States", "Italy", "Germany")
g3 <- ggplot(datos_scatter,
  aes(x = pib_per_capita_usd, y = usuarios_internet_pct)) +
  geom_point(alpha = 0.65, color = "#17527C", size = 2.2) +
  geom_text(
    data = filter(datos_scatter, country %in% etiquetas_paises),
    aes(label = country), vjust = -0.65, size = 3, check_overlap = TRUE
  ) +
  scale_x_log10(labels = formatear_numero) +
  labs(title = "Ingreso y usuarios de internet",
                subtitle = "Cada punto representa un pais o territorio (2023)",
                x = "PIB per capita (USD; escala logaritmica)",
                y = "Personas que usan internet (%)") +
  theme_minimal(base_size = 13)
guardar_figura(g3, "bm_03_pib_internet.png")

# ------------------------------------------------------------------------
# GRAFICO 4: 15 mayores mercados importadores en dolares corrientes.
# ------------------------------------------------------------------------
top_importaciones <- bm %>%
  filter(!is.na(importaciones_usd), importaciones_usd > 0) %>%
  arrange(desc(importaciones_usd), country) %>%
  slice_head(n = 15)
top_importaciones <- top_importaciones %>%
  mutate(importaciones_miles_millones = importaciones_usd / 1e9)
print(top_importaciones %>% select(country, importaciones_miles_millones))
g4 <- ggplot(top_importaciones,
  aes(x = reorder(country, importaciones_miles_millones),
               y = importaciones_miles_millones)) +
  geom_col(fill = "#D0A21B", width = 0.70) +
  geom_text(aes(label = format(round(importaciones_miles_millones),
                      big.mark = ".", decimal.mark = ",", trim = TRUE)), hjust = -0.12, size = 3.1) +
  coord_flip() +
  scale_y_continuous(expand = expansion(mult = c(0, 0.19))) +
  labs(title = "Top 15 paises por importaciones totales (2023)",
                subtitle = "Importaciones de bienes y servicios | WDI NE.IMP.GNFS.CD",
                x = NULL, y = "Miles de millones de USD corrientes") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.major.y = element_blank())
guardar_figura(g4, "bm_04_top_importaciones_usd.png", ancho = 11, alto = 7)

# ------------------------------------------------------------------------
# GRAFICO 5: crecimiento economico por region.
# ------------------------------------------------------------------------
datos_region <- bm %>%
  filter(!is.na(crecimiento_pib_pct), !is.na(region))
g5 <- ggplot(datos_region,
  aes(x = region, y = crecimiento_pib_pct)) +
  geom_boxplot(fill = "#9ECAE1", outlier.color = "#CF5C36") +
  coord_flip() +
  labs(title = "Crecimiento del PIB por region (2023)",
                subtitle = "Distribucion transversal de tasas de crecimiento real",
                x = NULL, y = "Crecimiento anual del PIB (%)") +
  theme_minimal(base_size = 12)
guardar_figura(g5, "bm_05_boxplot_crecimiento_region.png", alto = 7)

# ------------------------------------------------------------------------
# GRAFICO 6: correlaciones de Spearman entre indicadores.
# ------------------------------------------------------------------------
datos_cor <- bm %>%
  mutate(log_pib_pc = ifelse(pib_per_capita_usd > 0,
                                   log10(pib_per_capita_usd), NA_real_),
                log_poblacion = ifelse(poblacion > 0,
                                      log10(poblacion), NA_real_)) %>%
  select(log_pib_pc, log_poblacion,
                importaciones_pib_pct, usuarios_internet_pct, crecimiento_pib_pct)
matriz_cor <- cor(datos_cor, method = "spearman", use = "pairwise.complete.obs")
datos_matriz <- as.data.frame(as.table(matriz_cor))
names(datos_matriz) <- c("variable_x", "variable_y", "correlacion")
g6 <- ggplot(datos_matriz,
  aes(x = variable_x, y = variable_y, fill = correlacion)) +
  geom_tile(color = "white") +
  geom_text(aes(label = sprintf("%.2f", correlacion)), size = 3.5) +
  scale_fill_gradient2(low = "#B2182B", mid = "#FFFFFF",
                                 high = "#2166AC", midpoint = 0,
                                 limits = c(-1, 1)) +
  coord_equal() +
  labs(title = "Correlaciones de Spearman",
                subtitle = "Variables macroeconomicas (2023)",
                x = NULL, y = NULL, fill = "Rho") +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
guardar_figura(g6, "bm_06_correlaciones.png", ancho = 10, alto = 7)

# ------------------------------------------------------------------------
# GRAFICO 10: MAPA COROPLETICO DEL PIB POR HABITANTE.
# Ajustes visuales: leyenda vertical y etiquetas compactas para evitar solapes.
# ------------------------------------------------------------------------
mapa_base <- preparar_mapa_mundial()
valores_mapa <- bm %>%
  transmute(iso3c,
    pib_mapa = if_else(!is.na(pib_per_capita_usd) &
       pib_per_capita_usd > 0, pib_per_capita_usd, NA_real_))
mapa_pib <- left_join(mapa_base, valores_mapa, by = "iso3c")

g10 <- ggplot(mapa_pib,
  aes(x = long, y = lat, group = group, fill = pib_mapa)) +
  geom_polygon(color = "#FFFFFF", linewidth = 0.14) +
  coord_quickmap() +
  scale_fill_gradientn(
    colours = c("#FFF6CF", "#EFCB5D", "#D49C19", "#7B631E", "#28354A"),
    trans = "log10", na.value = "#DCE1E6",
    breaks = c(1000, 5000, 20000, 100000),
    labels = c("1k", "5k", "20k", "100k"),
    name = "PIB por
habitante",
    guide = guide_colorbar(
      title.position = "top", title.hjust = 0.5,
      barheight = grid::unit(4.7, "cm"),
      barwidth = grid::unit(0.55, "cm")
    )
  ) +
  labs(
    title = "PIB por habitante en el mundo (2023)",
    subtitle = "Mapa coropletico | USD corrientes | escala de colores logaritmica",
    caption = "Fuente: Banco Mundial (WDI). Poligonos: paquete maps. Gris = sin dato / sin correspondencia."
  ) +
  theme_void(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "#F7F9FB", color = NA),
    panel.background = element_rect(fill = "#F7F9FB", color = NA),
    legend.position = "right",
    plot.title = element_text(face = "bold", size = 17),
    plot.subtitle = element_text(color = "#44505F"),
    plot.caption = element_text(color = "#6A737F", size = 9),
    plot.margin = margin(8, 15, 8, 15)
  )
guardar_figura(g10, "bm_10_mapa_pib_pc.png", ancho = 13, alto = 7)

