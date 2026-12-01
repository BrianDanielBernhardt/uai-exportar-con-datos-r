# Proyecto completo: Caso principal Banco Mundial + BACI si está preparado.
source("ejecutar_banco_mundial.R", encoding = "UTF-8")
ruta_baci <- "data/baci_argentina_HS22_2022_2024_V202601.csv"
if (file.exists(ruta_baci)) {
  source("ejecutar_baci_argentina.R", encoding = "UTF-8")
} else {
  message("BACI opcional no ejecutado: primero prepara el CSV con R/06 o súbelo a Posit Cloud.")
}
message("Caso Rosario: ejecutar por separado SOLO con datos autorizados.")
