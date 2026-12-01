# ============================================================================
# BACI - SERIES 2022-2024: STACKED AREA
# Se conservan solo 3 años, porque HS22 V202601 cubre 2022, 2023, 2024.
# No interpolamos años adicionales ni inventamos meses.
# ============================================================================
source("R/00_utilidades.R", encoding = "UTF-8")

ruta <- "data/baci_argentina_HS22_2022_2024_V202601.csv"

baci <- read_csv(ruta, show_col_types = FALSE,
  col_types = cols(t = col_integer(), i = col_integer(),
                          j = col_integer(), k = col_character(),
                          v = col_double(), q = col_double()))
paises <- read_csv("data/baci_paises_V202601.csv", show_col_types = FALSE)
codigo_arg <- unique(paises$country_code[paises$country_iso3 == "ARG"])

# PASO 1. Convertir los registros a una tabla de año / dirección / capítulo.
series <- baci %>%
  mutate(
    tipo = ifelse(i == codigo_arg, "Exportaciones", "Importaciones"),
    hs2 = substr(k, 1, 2),
    valor_millones = v / 1000) %>%
  group_by(t, tipo, hs2) %>%
  summarise(valor = sum(valor_millones), .groups = "drop")

# PASO 2. Elegir los 6 capítulos más importantes en los TRES años combinados.
# Así los colores representan SIEMPRE las mismas categorías en ambos gráficos.
principales <- series %>%
  group_by(hs2) %>%
  summarise(valor = sum(valor), .groups = "drop") %>%
  arrange(desc(valor)) %>%
  slice_head(n = 6) %>%
  pull(hs2)

composicion <- series %>%
  mutate(categoria = ifelse(hs2 %in% principales,
                                          paste0("HS ", hs2), "Otros")) %>%
  group_by(t, tipo, categoria) %>%
  summarise(valor = sum(valor), .groups = "drop")

# Añadir explícitamente combinaciones sin flujo POSITIVO, con valor cero.
# Sin este paso un área podría conectar 2022 con 2024 y aparentar que había
# un valor positivo en 2023 cuando la categoría en ese año no está registrada.
cuadricula <- expand.grid(t = 2022:2024,
                         tipo = c("Exportaciones", "Importaciones"),
                         categoria = c(paste0("HS ", principales), "Otros"),
                         stringsAsFactors = FALSE)
composicion <- left_join(cuadricula, composicion,
                                by = c("t", "tipo", "categoria")) %>%
  mutate(valor = coalesce(valor, 0)) %>%
  group_by(t, tipo) %>%
  mutate(porcentaje = 100 * valor / sum(valor)) %>%
  ungroup()

# TABLA 9: control de sumas. Cada año y dirección debe sumar 100%.
control <- composicion %>%
  group_by(t, tipo) %>%
  summarise(total_porcentaje = sum(porcentaje),
                   millones_usd = sum(valor), .groups = "drop")
print(control)

# TABLA 10: porcentaje de cada capítulo año por año.
print(composicion %>% select(t, tipo, categoria, porcentaje) %>%
      arrange(tipo, categoria, t), n = 50)

# PASO 3. Área APILADA al 100% (el total de cada año vale exactamente 100).
# Tres puntos anuales: muestra cambios de composición, NO ciclos mensuales.
g12 <- ggplot(composicion,
  aes(x = t, y = porcentaje, fill = categoria)) +
  geom_area(position = "stack", alpha = .9) +
  facet_wrap(~tipo, ncol = 1) +
  scale_x_continuous(breaks = 2022:2024) +
  scale_y_continuous(breaks = seq(0, 100, 25),
                              labels = function(x) paste0(x, "%")) +
  coord_cartesian(ylim = c(0, 100)) +
  labs(title = "Argentina: composición comercial por HS2 (2022-2024)",
                subtitle = "Áreas apiladas al 100% · seis capítulos principales y Otros",
                x = "Año", y = "Porcentaje del valor FOB", fill = "Capítulo") +
  theme_minimal(base_size = 12)
guardar_figura(g12, "baci_12_area_100_2022_2024.png", ancho = 11, alto = 8)

# PASO 4. Misma figura con VALORES, no porcentajes (los totales pueden cambiar).
g13 <- ggplot(composicion,
  aes(x = t, y = valor, fill = categoria)) +
  geom_area(position = "stack", alpha = .9) +
  facet_wrap(~tipo, ncol = 1, scales = "free_y") +
  scale_x_continuous(breaks = 2022:2024) +
  labs(title = "Argentina: valor comercial por HS2 (2022-2024)",
                subtitle = "Áreas apiladas en niveles: millones de USD corrientes",
                x = "Año", y = "Millones de USD, FOB armonizado", fill = "Capítulo") +
  theme_minimal(base_size = 12)
guardar_figura(g13, "baci_13_area_valores_2022_2024.png", ancho = 11, alto = 8)

