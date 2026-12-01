# 00 - FUNCIONES DE APOYO
# No es necesario explicar estas funciones durante la clase.
# Cada script las carga con source("R/00_utilidades.R").

library(dplyr)
library(ggplot2)
library(readr)
library(maps)
library(countrycode)

# Guardar los graficos siempre como PNG en la carpeta output/.
guardar_figura <- function(grafico, nombre, ancho = 10, alto = 6) {
  dir.create("output", showWarnings = FALSE, recursive = TRUE)
  ggsave(filename = file.path("output", nombre), plot = grafico,
         width = ancho, height = alto, units = "in", dpi = 160, bg = "white")
}

# Mostrar el separador de miles con punto, para facilitar la lectura.
formatear_numero <- function(x) {
  format(x, big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
}

# Obtener los poligonos mundiales y asociarlos con codigos ISO3.
# Esta preparacion permite pintar mapas sin instalar sf ni terra.
preparar_mapa_mundial <- function() {
  mapa <- map_data("world")
  codigos <- data.frame(region = unique(mapa$region))
  equivalencias <- c(
    "USA" = "USA", "UK" = "GBR", "Russia" = "RUS",
    "Taiwan" = "TWN", "South Korea" = "KOR", "North Korea" = "PRK",
    "Ivory Coast" = "CIV", "Democratic Republic of the Congo" = "COD",
    "Republic of Congo" = "COG", "Czech Republic" = "CZE",
    "Venezuela" = "VEN", "Vietnam" = "VNM", "Iran" = "IRN",
    "Syria" = "SYR", "Bolivia" = "BOL", "Tanzania" = "TZA",
    "Laos" = "LAO", "Macedonia" = "MKD", "Burma" = "MMR",
    "Kosovo" = "XKX"
  )
  codigos$iso3c <- countrycode(
    codigos$region, origin = "country.name", destination = "iso3c",
    custom_match = equivalencias, warn = FALSE
  )
  mapa %>% left_join(codigos, by = "region")
}
