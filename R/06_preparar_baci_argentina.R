# ============================================================================
# BACI - PREPARACION TECNICA DE DATOS (UNA SOLA VEZ, preferible fuera de clase)
# Fuente: CEPII BACI HS22, release V202601. Años 2022, 2023 y 2024.
# Descarga original: https://www.cepii.fr/CEPII/en/bdd_modele/bdd_modele_item.asp?id=37
#
# NO intentamos cargar el mundo entero de golpe en R.
# Leemos cada CSV anual por BLOQUES y conservamos solo Argentina.
# Requiere readr (ya utilizado en el seminario), no paquetes adicionales.
# ============================================================================

source("R/00_utilidades.R", encoding = "UTF-8")

# 1) Descargar de CEPII la versión oficial HS22 y guardarla con ESTE nombre:
zip_origen <- "data/raw/BACI_HS22_V202601.zip"
anios <- 2022:2024
version <- "202601"
archivos_esperados <- c(paste0("BACI_HS22_Y", anios, "_V", version, ".csv"),
                        paste0("country_codes_V", version, ".csv"),
                        paste0("product_codes_HS22_V", version, ".csv"))
if (!file.exists(zip_origen) &&
    !all(file.exists(file.path("data", "raw", archivos_esperados)))) {
  stop(paste0("Falta el ZIP original o los cinco CSV originales en data/raw/.\n",
    "Descarga BACI HS22 V202601 desde CEPII. Preparar localmente es mejor; el ZIP es muy grande."))
}
lista_zip <- if (file.exists(zip_origen)) unzip(zip_origen, list = TRUE)$Name else character()


# Esta función abre SOLO el archivo solicitado del ZIP, y luego lo borra.
# Algunos ZIP incluyen una carpeta interna; por eso buscamos por basename().
extraer_archivo <- function(nombre) {
  candidato_local <- file.path("data", "raw", nombre)
  if (file.exists(candidato_local)) return(candidato_local)
  entradas <- lista_zip[basename(lista_zip) == nombre]
  if (length(entradas) != 1L) stop("Archivo no encontrado en ZIP: ", nombre)
  carpeta_temp <- file.path(tempdir(), "baci_uai")
  dir.create(carpeta_temp, recursive = TRUE, showWarnings = FALSE)
  unzip(zip_origen, files = entradas, exdir = carpeta_temp)
  ruta <- file.path(carpeta_temp, entradas)
  if (!file.exists(ruta)) stop("No se pudo extraer: ", entradas)
  ruta
}

# 2) Leer los metadatos oficiales (países y productos HS6).
nombre_paises <- paste0("country_codes_V", version, ".csv")
nombre_productos <- paste0("product_codes_HS22_V", version, ".csv")
ruta_paises <- extraer_archivo(nombre_paises)
ruta_productos <- extraer_archivo(nombre_productos)

paises <- read_csv(ruta_paises, show_col_types = FALSE,
                          col_types = cols(.default = col_guess(),
                                                 country_code = col_integer(),
                                                 country_iso3 = col_character()))
productos <- read_csv(ruta_productos, show_col_types = FALSE,
                             col_types = cols(.default = col_character()))
stopifnot(all(c("country_code", "country_name", "country_iso3") %in% names(paises)))
stopifnot(all(c("code", "description") %in% names(productos)))
productos$code <- trimws(productos$code)
# Los códigos oficiales son cadenas de 6 dígitos, incluso si empiezan con 0.
if (anyNA(productos$code) || any(!grepl("^[0-9]{6}$", productos$code))) {
  stop("El diccionario HS6 no contiene códigos de 6 dígitos; revisar CSV de CEPII.")
}

# La referencia es el diccionario oficial: no asumimos a mano el código numérico.
codigo_arg <- unique(paises$country_code[paises$country_iso3 == "ARG"])
if (length(codigo_arg) != 1L || is.na(codigo_arg)) stop("Código ARG no único.")
codigo_arg

write_csv(paises, "data/baci_paises_V202601.csv")
write_csv(productos, "data/baci_productos_HS22_V202601.csv")

# 3) CSV de salida: los tres años JUNTOS para análisis temporal.
ruta_salida <- "data/baci_argentina_HS22_2022_2024_V202601.csv"
ruta_temporal <- paste0(ruta_salida, ".parcial")
if (file.exists(ruta_temporal)) file.remove(ruta_temporal)

# Solo se guarda una fila si i (exportador) o j (importador) es Argentina.
# read_csv_chunked evita ocupar mucha memoria RAM.
conteo <- integer(length(anios))
for (indice in seq_along(anios)) {
  anio <- anios[indice]
  nombre_anual <- paste0("BACI_HS22_Y", anio, "_V", version, ".csv")
  ruta_anual <- extraer_archivo(nombre_anual)
  

  # El callback recibe un pequeño bloque de filas y deja pasar solo Argentina.
  callback <- SideEffectChunkCallback$new(function(bloque, posicion) {
    sub <- bloque[!is.na(bloque$i) & !is.na(bloque$j) &
                   (bloque$i == codigo_arg | bloque$j == codigo_arg), ]
    if (nrow(sub) > 0L) {
      write_csv(sub, ruta_temporal, append = file.exists(ruta_temporal))
      conteo[indice] <<- conteo[indice] + nrow(sub)
    }
  })

  read_csv_chunked(
    file = ruta_anual, callback = callback, chunk_size = 100000,
    col_types = cols(
      t = col_integer(), i = col_integer(),
      j = col_integer(), k = col_character(),
      v = col_double(), q = col_double()),
    progress = FALSE)

  if (conteo[indice] == 0L) stop("No se encontraron registros de Argentina en ", anio)
  conteo[indice]
  # Borrar el CSV mundial temporal extraído, sin borrar archivos del usuario.
  if (!identical(ruta_anual, file.path("data", "raw", nombre_anual))) unlink(ruta_anual)
}

# 4) Solo reemplazar el CSV definitivo si TODOS los años terminaron bien.
if (!file.rename(ruta_temporal, ruta_salida)) stop("No se pudo guardar el CSV final.")
ruta_salida
