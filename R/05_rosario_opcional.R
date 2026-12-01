# ========================================================================
# CASO 2 (OPCIONAL) - DATOS DE LA ADUANA DE ROSARIO, AGOSTO DE 2025
# Ejecutar: source('ejecutar_rosario_opcional.R')
# Fuente: archivo Agosto.xlsx aportado para la clase, con IDs anonimizados.
# IMPORTANTE: estados operativos sin validar; NO son totales oficiales.
# ========================================================================
source("R/00_utilidades.R", encoding = "UTF-8")

archivo <- "data/rosario_agosto_2025_demo.csv"
ros <- read_csv(archivo, show_col_types = FALSE,
                       col_types = cols(
                         operacion_id = col_character(),
                         item_id = col_character(),
                         estado = col_character(),
                         capitulo_ncm = col_character(),
                         via_transporte = col_character(),
                         pais_destino = col_character(),
                         fob_usd = col_double(),
                         kg_netos = col_double(),
                         unidad = col_character()
                       ))

print(table(ros$estado, useNA = "ifany"))

# 1) DIAGNOSTICO: una clave operacion_id + item_id puede aparecer varias veces.
# El conteo de filas NO es el conteo de items diferentes.
ros <- ros %>%
  mutate(clave = paste(operacion_id, item_id, sep = "__"))

# ¿Cuantas claves distintas hay? ¿Cuantos valores FOB son cero?
print(n_distinct(ros$clave))
print(sum(ros$fob_usd == 0, na.rm = TRUE))

# Figura A. Diferentes estados: mostrar el problema sin inventar equivalencias.
estados <- ros %>%
  count(estado, name = "registros")
print(estados)
ga <- ggplot(estados,
  aes(x = estado, y = registros)) +
  geom_col(fill = "#356C91", width = 0.65) +
  geom_text(aes(label = registros), vjust = -0.4) +
  scale_y_continuous(expand = expansion(mult = c(0, .13))) +
  labs(title = "Estados presentes en los registros",
                subtitle = "No interpretar como cantidades definitivas exportadas",
                x = "Codigo de estado", y = "Filas originales") +
  theme_minimal(base_size = 13)
guardar_figura(ga, "rosario_01_estados.png")

# 2) PARA UNA DEMOSTRACION NO OFICIAL:
# Conservamos una fila por clave. Priorizamos la fila con FOB mas alto,
# pues la fuente contiene muchas filas duplicadas con FOB=0 y sin unidad.
# Esta regla se usa exclusivamente con fines didacticos, y hay que validarla
# antes de cualquier informe o suma oficial.
ros_unicos <- ros %>%
  arrange(desc(fob_usd), desc(kg_netos)) %>%
  distinct(clave, .keep_all = TRUE)

# 3) Seleccionamos SOLO estado AUTO con FOB positivo para una ilustracion.
# No afirmamos que AUTO represente exportaciones efectivamente realizadas.
# Si la UAI confirma otro criterio operativo, se debe revisar este filtro.
ejemplo <- ros_unicos %>%
  filter(estado == "AUTO", !is.na(fob_usd), fob_usd > 0,
                !is.na(pais_destino), pais_destino != "")

# Figura B. Principales paises segun valor FOB del SUBCONJUNTO AUTO.
destinos <- ejemplo %>%
  group_by(pais_destino) %>%
  summarise(fob = sum(fob_usd), .groups = "drop") %>%
  slice_max(fob, n = 12, with_ties = FALSE)
print(destinos)
gb <- ggplot(destinos,
  aes(x = reorder(pais_destino, fob), y = fob / 1e6)) +
  geom_col(fill = "#1D7087") +
  coord_flip() +
  labs(title = "Destinos del subconjunto de demostracion",
                subtitle = "Solo estado AUTO; FOB positivo; NO son totales oficiales",
                x = NULL, y = "FOB declarado (millones de USD)") +
  theme_minimal(base_size = 12)
guardar_figura(gb, "rosario_02_destinos_subconjunto.png", alto = 7)

# Figura C. Capitulos NCM: los primeros dos digitos del codigo arancelario.
capitulos <- ejemplo %>%
  group_by(capitulo_ncm) %>%
  summarise(fob = sum(fob_usd), .groups = "drop") %>%
  slice_max(fob, n = 12, with_ties = FALSE)
gc <- ggplot(capitulos,
  aes(x = reorder(capitulo_ncm, fob), y = fob / 1e6)) +
  geom_col(fill = "#69834C") +
  coord_flip() +
  labs(title = "Capitulos NCM del subconjunto de demostracion",
                subtitle = "Agrupacion por dos digitos; interpretacion operativa pendiente",
                x = "Capitulo NCM (2 digitos)", y = "FOB declarado (millones de USD)") +
  theme_minimal(base_size = 12)
guardar_figura(gc, "rosario_03_capitulos_ncm.png")

# Figura D. Modalidades de transporte.
transportes <- ejemplo %>%
  group_by(via_transporte) %>%
  summarise(fob = sum(fob_usd), .groups = "drop")
gd <- ggplot(transportes,
  aes(x = reorder(via_transporte, fob), y = fob / 1e6)) +
  geom_col(fill = "#7B5A90") +
  coord_flip() +
  labs(title = "Transporte en el subconjunto de demostracion",
                subtitle = "FOB de registros AUTO con FOB positivo; NO total oficial",
                x = NULL, y = "FOB declarado (millones de USD)") +
  theme_minimal(base_size = 12)
guardar_figura(gd, "rosario_04_vias_transporte.png")

