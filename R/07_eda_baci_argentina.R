# ============================================================================
# BACI - ANALISIS EXPLORATORIO DE ARGENTINA (2024)
# Para enseñar: ejecutar este archivo POR BLOQUES en RStudio / Posit Cloud.
# Antes debe existir el recorte preparado por el script 06.
#
# CONCEPTOS: importar CSV, valores faltantes, duplicados, filtros, mutate,
# left_join, group_by, summarise, tablas, barras, boxplot, densidad,
# scatterplot, mapas, HS2 y HS6.
# No se guardan tablas: solo PNG en output/. Las tablas se imprimen aquí.
# ============================================================================

source("R/00_utilidades.R", encoding = "UTF-8")

# 1. IMPORTACION --------------------------------------------------------------
ruta <- "data/baci_argentina_HS22_2022_2024_V202601.csv"

# Las seis columnas del archivo original BACI son t, i, j, k, v y q.
# k se lee como TEXTO: 010121 y 10121 no son el mismo código HS.
baci <- read_csv(ruta, show_col_types = FALSE,
  col_types = cols(t = col_integer(), i = col_integer(),
                          j = col_integer(), k = col_character(),
                          v = col_double(), q = col_double()))
paises <- read_csv("data/baci_paises_V202601.csv", show_col_types = FALSE)
productos <- read_csv("data/baci_productos_HS22_V202601.csv", show_col_types = FALSE,
  col_types = cols(.default = col_character()))

# TABLA 1: vistazo inicial. También podemos usar View(baci) en Posit Cloud.
print(names(baci))
print(nrow(baci))
print(ncol(baci))
print(head(baci, 6))

# 2. CONTROL DE CALIDAD --------------------------------------------------------
# NA significa valor faltante; no debemos convertir NA automáticamente en cero.
print(colSums(is.na(baci)))
clave <- paste(baci$t, baci$i, baci$j, baci$k, sep = "_")
print(sum(duplicated(clave)))

# 3. FILTRO: solo 2024 --------------------------------------------------------
# i = exportador; j = importador. El código de Argentina sale del diccionario.
codigo_arg <- unique(paises$country_code[paises$country_iso3 == "ARG"])

# En BACI: i es el exportador, j es el importador.
# Mostramos los dos filtros por separado para explicarlos en clase.
exportaciones <- baci %>%
  filter(t == 2024, i == codigo_arg) %>%
  mutate(tipo = "Exportaciones", socio_codigo = j)

importaciones <- baci %>%
  filter(t == 2024, j == codigo_arg) %>%
  mutate(tipo = "Importaciones", socio_codigo = i)

# Volvemos a unirlos en una sola tabla para comparar ambos flujos.
flujos <- bind_rows(exportaciones, importaciones) %>%
  mutate(hs2 = substr(k, 1, 2),
         valor_millones = v / 1000)

# 4. UNIONES: reemplazar códigos numéricos por nombres de países y productos.
# Es importante usar left_join(), que mantiene TODOS los flujos de Argentina.
socios <- paises %>%
  transmute(socio_codigo = as.integer(country_code),
                   socio = country_name, socio_iso3 = country_iso3)
flujos <- flujos %>% left_join(socios, by = "socio_codigo") %>%
  mutate(socio = coalesce(socio, paste0("Código ", socio_codigo)))

# Diccionario de productos HS6 (descripción oficial del archivo BACI).
productos <- productos %>%
  transmute(k = code, descripcion_hs6 = description) %>%
  distinct(k, .keep_all = TRUE)
flujos <- flujos %>% left_join(productos, by = "k")

# TABLA 2: totales y número de flujos (observaciones país-país-HS6).
resumen <- flujos %>% group_by(tipo) %>%
  summarise(flujos_hs6 = n(),
                   millones_usd = sum(valor_millones), .groups = "drop")
print(resumen)

exportaciones <- flujos %>% filter(tipo == "Exportaciones")
importaciones <- flujos %>% filter(tipo == "Importaciones")

# 5. TOP DE SOCIOS ------------------------------------------------------------
top_destinos <- exportaciones %>%
  group_by(socio) %>% summarise(total = sum(valor_millones), .groups = "drop") %>%
  arrange(desc(total)) %>% slice_head(n = 12)
top_origenes <- importaciones %>%
  group_by(socio) %>% summarise(total = sum(valor_millones), .groups = "drop") %>%
  arrange(desc(total)) %>% slice_head(n = 12)

# Tablas de socios comerciales (se muestran en la consola).
print(top_destinos)
print(top_origenes)

g1 <- ggplot(top_destinos,
  aes(x = reorder(socio, total), y = total)) +
  geom_col(fill = "#D0A21B") + coord_flip() +
  labs(title = "Argentina: destinos principales de exportación (2024)",
                x = NULL, y = "Millones de USD, FOB armonizado") +
  theme_minimal(base_size = 12)
guardar_figura(g1, "baci_01_destinos_2024.png", ancho = 11, alto = 7)

g2 <- ggplot(top_origenes,
  aes(x = reorder(socio, total), y = total)) +
  geom_col(fill = "#24878C") + coord_flip() +
  labs(title = "Argentina: orígenes principales de importación (2024)",
                x = NULL, y = "Millones de USD, FOB armonizado") +
  theme_minimal(base_size = 12)
guardar_figura(g2, "baci_02_origenes_2024.png", ancho = 11, alto = 7)

# 6. CODIGOS HS ---------------------------------------------------------------
# HS6 = producto detallado. HS2 = capítulo; útil para analizar composición.
top_hs2 <- exportaciones %>%
  group_by(hs2) %>% summarise(total = sum(valor_millones), .groups = "drop") %>%
  arrange(desc(total)) %>% slice_head(n = 12)
print(top_hs2)

g3 <- ggplot(top_hs2,
  aes(x = reorder(hs2, total), y = total)) +
  geom_col(fill = "#516E9D") + coord_flip() +
  labs(title = "Argentina: capítulos HS2 más exportados (2024)",
                x = "Código de capítulo HS2", y = "Millones de USD") +
  theme_minimal(base_size = 13)
guardar_figura(g3, "baci_03_capitulos_hs2.png")

# Tabla HS6: los productos de seis dígitos más importantes de Argentina.
top_hs6 <- exportaciones %>%
  group_by(k, descripcion_hs6) %>%
  summarise(total = sum(valor_millones), .groups = "drop") %>%
  arrange(desc(total)) %>% slice_head(n = 10)
print(top_hs6, n = 10)

g4 <- ggplot(top_hs6,
  aes(x = reorder(k, total), y = total)) +
  geom_col(fill = "#8D699E") + coord_flip() +
  labs(title = "Argentina: productos HS6 más exportados (2024)",
                subtitle = "Los nombres completos de HS6 figuran en la tabla de la consola",
                x = "Código de producto HS6", y = "Millones de USD") +
  theme_minimal(base_size = 13)
guardar_figura(g4, "baci_04_productos_hs6.png")

# 7. GRAFICO APILADO AL 100%: DOS BARRAS (EXPORTACIONES / IMPORTACIONES).
# ifelse() asigna una etiqueta a cada fila, NO es un bloque de control.
# No hace falta una serie temporal para comparar la composición de 2024.
capitulos_principales <- flujos %>%
  group_by(hs2) %>% summarise(total = sum(valor_millones), .groups = "drop") %>%
  arrange(desc(total)) %>% slice_head(n = 6) %>% pull(hs2)

comp <- flujos %>%
  mutate(categoria = ifelse(hs2 %in% capitulos_principales,
                                          paste0("HS ", hs2), "Otros")) %>%
  group_by(tipo, categoria) %>%
  summarise(valor = sum(valor_millones), .groups = "drop") %>%
  group_by(tipo) %>% mutate(porcentaje = 100 * valor / sum(valor)) %>%
  ungroup()
print(comp)

g5 <- ggplot(comp,
  aes(x = tipo, y = porcentaje, fill = categoria)) +
  geom_col(width = 0.6, color = "white") +
  scale_y_continuous(breaks = seq(0, 100, 20),
                              labels = function(x) paste0(x, "%")) +
  coord_cartesian(ylim = c(0, 100)) +
  labs(title = "Composición del comercio argentino por HS2 (2024)",
                subtitle = "Los seis capítulos mayores (ambos flujos juntos) y Otros",
                x = NULL, y = "Porcentaje del valor", fill = "Capítulo") +
  theme_minimal(base_size = 12)
guardar_figura(g5, "baci_05_barras_100_hs2.png")

# 8. BOXPLOT: DISTRIBUCION DEL TAMAÑO DE CADA FLUJO.
# La unidad observacional NO es la empresa, sino año-exportador-importador-HS6.
# log10 permite mostrar valores extremadamente desiguales.
flujos <- flujos %>% mutate(log10_valor = log10(v))
g6 <- ggplot(flujos,
  aes(x = tipo, y = log10_valor, fill = tipo)) +
  geom_boxplot(outlier.alpha = .12, show.legend = FALSE) +
  labs(title = "Distribución del valor de los flujos (2024)",
                subtitle = "Boxplot: mediana, cuartiles y posibles valores extremos",
                x = NULL, y = "log10(valor en miles de USD)") +
  theme_minimal(base_size = 12)
guardar_figura(g6, "baci_06_boxplot.png")

# TABLA 8 - cuantiles, para explicar lo que representa el boxplot.
cuartiles <- flujos %>%
  group_by(tipo) %>%
  summarise(Q1 = quantile(log10_valor, 0.25),
            mediana = median(log10_valor),
            Q3 = quantile(log10_valor, 0.75))
print(cuartiles)

# 9. DENSIDAD: forma de la distribución; área bajo cada curva = 1.
# No representa participación comercial en dólares.
g7 <- ggplot(flujos,
  aes(x = log10_valor, fill = tipo, color = tipo)) +
  geom_density(alpha = .28, adjust = 1.3) +
  labs(title = "Densidad de los valores por flujo (2024)",
                subtitle = "Cada observación cuenta una vez (no ponderado por valor)",
                x = "log10(valor en miles de USD)", y = "Densidad", fill = "Flujo", color = "Flujo") +
  theme_minimal(base_size = 12)
guardar_figura(g7, "baci_07_densidad.png")

# 10. SCATTERPLOT: valor versus cantidad (solo cantidades > 0).
# Se toman como máximo 15000 puntos para que el gráfico sea liviano.
# Comparar USD y toneladas NO equivale a calcular precios unitarios comparables
# entre HS6 diferentes: los productos son heterogéneos.
scatter <- flujos %>% filter(!is.na(q), q > 0, v > 0)
set.seed(2026)  # reproducible: mismos puntos en cada ejecución.
scatter <- scatter %>% slice_sample(n = min(15000, nrow(scatter)))

g8 <- ggplot(scatter,
  aes(x = q, y = v, color = tipo)) +
  geom_point(alpha = .19, size = 1.0) +
  scale_x_log10() + scale_y_log10() +
  labs(title = "Cantidad versus valor por flujo HS6 (2024)",
                subtitle = "Muestra aleatoria reproducible; ejes logarítmicos",
                x = "Toneladas por flujo (escala log)",
                y = "Miles de USD por flujo (escala log)", color = "Flujo") +
  theme_minimal(base_size = 12)
guardar_figura(g8, "baci_08_scatter_cantidad_valor.png")

# 11. DOS MAPAS: exportaciones hacia socios / importaciones desde socios.
# Reutilizamos las mismas funciones y los mismos paquetes del Banco Mundial.
# El mapa usa ISO3 para colorear países y excluye códigos BACI sin ISO3 válido.
mapa_base <- preparar_mapa_mundial()

mapa_direccion <- function(tabla, titulo, nombre) {
  socios_valor <- tabla %>%
    filter(!is.na(socio_iso3), socio_iso3 != "") %>%
    group_by(socio_iso3) %>%
    summarise(total = sum(valor_millones), .groups = "drop")
  mapa <- mapa_base %>%
    left_join(socios_valor, by = c("iso3c" = "socio_iso3"))

  figura <- ggplot(mapa,
    aes(x = long, y = lat, group = group, fill = total)) +
    geom_polygon(color = "white", linewidth = .10) +
    coord_quickmap() +
    scale_fill_gradientn(
      colours = c("#FBE6A0", "#E1A434", "#8E6936", "#243D52"),
      trans = "log10", na.value = "#DADEE2", name = "Millones USD") +
    labs(title = titulo,
      subtitle = "CEPII BACI HS22 · 2024 · valor FOB armonizado (escala log)",
      caption = "Gris: sin flujo positivo identificado o sin correspondencia cartográfica.") +
    theme_void(base_size = 12) +
    theme(legend.position = "right", plot.title = element_text(face = "bold"))
  guardar_figura(figura, nombre, ancho = 13, alto = 7)
}

mapa_direccion(exportaciones, "Argentina: destinos de exportación",
               "baci_09_mapa_destinos.png")
mapa_direccion(importaciones, "Argentina: orígenes de importación",
               "baci_10_mapa_origenes.png")

# 12. HEATMAP DE HS2: distribución relativa por tipo de comercio.
# Misma selección de capítulos para ambos tipos; luego calculamos porcentaje.
heat <- comp %>% filter(categoria != "Otros")
g11 <- ggplot(heat,
  aes(x = tipo, y = categoria, fill = porcentaje)) +
  geom_tile(color = "white", linewidth = 1) +
  geom_text(aes(label = sprintf("%.1f%%", porcentaje)), size = 4) +
  scale_fill_gradient(low = "#F4F7FA", high = "#145A73") +
  labs(title = "Participación de capítulos HS2 (2024)",
                subtitle = "Porcentaje del valor total de cada flujo (Otros no mostrado)",
                x = NULL, y = NULL, fill = "Participación (%)") +
  theme_minimal(base_size = 12)
guardar_figura(g11, "baci_11_heatmap_hs2.png", ancho = 9, alto = 6)

