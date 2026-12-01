# 02 - PRIMEROS PASOS EN R: EXPLORAR UN DATASET
# Ejecutar bloques seleccionados con Ctrl+Enter (o Cmd+Enter en Mac).

source("R/00_utilidades.R", encoding = "UTF-8")

# 1. Leer datos
bm <- read_csv("data/banco_mundial_2023.csv", show_col_types = FALSE)

# 2. Reconocer el tamaño y las variables
print(nrow(bm))          # Numero de observaciones
print(ncol(bm))          # Numero de columnas
print(head(bm))          # Primeras seis filas
print(names(bm))         # Nombres de las columnas
str(bm)           # Tipo de cada columna

# 3. Describir una variable numerica
print(summary(bm$pib_per_capita_usd))
print(table(is.na(bm$pib_per_capita_usd)))  # TRUE indica un dato faltante

# 4. Filtro sencillo: PIB por habitante mayor a 20.000 USD
paises_ejemplo <- bm %>%
  filter(!is.na(pib_per_capita_usd), pib_per_capita_usd > 20000) %>%
  select(country, pib_per_capita_usd) %>%
  arrange(desc(pib_per_capita_usd))

print(head(paises_ejemplo, 10))
# Las tablas se muestran en RStudio, pero no se guardan en output/.
