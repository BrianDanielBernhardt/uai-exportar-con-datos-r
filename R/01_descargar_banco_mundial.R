# 01 - BANCO MUNDIAL: IMPORTAR DATOS DE 2023
# El CSV ya esta incluido en el repositorio para obtener los mismos resultados.
# No hace falta descargarlo de internet durante la clase.

source("R/00_utilidades.R", encoding = "UTF-8")

bm <- read_csv("data/banco_mundial_2023.csv", show_col_types = FALSE)

print(head(bm))       # Primeras filas
print(names(bm))      # Nombres de las columnas
print(nrow(bm))       # Cantidad de paises y territorios

# OPCIONAL: descargar datos nuevos desde el Banco Mundial.
# Para esta actividad se necesita el paquete WDI (install.packages("WDI")).
# No ejecutar esta parte durante la clase: altera la version del dataset.
# indicadores <- c(
#   pib_per_capita_usd = "NY.GDP.PCAP.CD",
#   poblacion = "SP.POP.TOTL",
#   crecimiento_pib_pct = "NY.GDP.MKTP.KD.ZG",
#   importaciones_pib_pct = "NE.IMP.GNFS.ZS",
#   importaciones_usd = "NE.IMP.GNFS.CD",
#   usuarios_internet_pct = "IT.NET.USER.ZS"
# )
# datos_nuevos <- WDI::WDI(country = "all", indicator = indicadores,
#                          start = 2023, end = 2023, extra = TRUE)
# datos_nuevos <- datos_nuevos %>%
#   filter(!is.na(region), region != "Aggregates", !is.na(iso3c))
# write_csv(datos_nuevos, "data/banco_mundial_2023_nuevo.csv")
