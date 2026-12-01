# Datos y permisos

- `banco_mundial_2023.csv`: copia de indicadores WDI, incluida y reproducible sin conexión después de instalar los paquetes.
- `baci_argentina_HS22_2022_2024_V202601.csv`, `baci_paises_V202601.csv`, `baci_productos_HS22_V202601.csv`: **se generan** con `R/06_preparar_baci_argentina.R` al descargar el ZIP mundial de CEPII. No están incluidos por ahora: no inventamos cifras. Leer `docs/BACI_INSTRUCCIONES.md`.
- `raw/`: archivo ZIP enorme de CEPII y temporales de preparación; NUNCA se versiona en GitHub.
- `rosario_agosto_2025_demo.csv`: se usa solo con autorización del Observatorio; no está redistribuido en el repositorio.

Los únicos archivos de `output/` son imágenes PNG. Las tablas se muestran en la consola de R.
