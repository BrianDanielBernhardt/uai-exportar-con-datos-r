# 00 - INSTALAR PAQUETES (una sola vez, en Posit Cloud o RStudio)
# Los tres casos usan los mismos cinco paquetes.
# Los paquetes que ya estan instalados NO se vuelven a instalar.

paquetes <- c("dplyr", "ggplot2", "readr", "maps", "countrycode")

# installed.packages() lista lo que ya tenemos.
instalados <- rownames(installed.packages())
faltan <- setdiff(paquetes, instalados)

# En Posit Cloud se usa el repositorio configurado en la plataforma.
# Con un vector vacio, R no instala ningun paquete.
install.packages(faltan)

# Para trabajar con el CSV de 2023 NO es necesario instalar WDI.
# Solo para descargar datos nuevos del Banco Mundial:
# install.packages("WDI")
