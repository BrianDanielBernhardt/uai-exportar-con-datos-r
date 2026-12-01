# Guía práctica — BACI Argentina en R (CEPII)

Seminario UAI · 3 de diciembre de 2026 · Complemento al caso Banco Mundial.

## ¿Qué datos estudiamos?

**Fuente:** CEPII BACI HS22, edición V202601 (publicada en enero de 2026), **2022–2024**. CEPII distribuye **un ZIP grande de datos mundiales** que contiene los CSV anuales y dos diccionarios. Página oficial: https://www.cepii.fr/CEPII/en/bdd_modele/bdd_modele_item.asp?id=37

Cada fila representa un flujo positivo **año-exportador-importador-producto HS6**, no una operación aduanera individual ni una empresa. Columnas: `t` año, `i` código numérico del exportador, `j` código numérico del importador, `k` producto HS6 (texto de 6 dígitos), `v` **miles de USD corrientes** y `q` **toneladas** (puede faltar). BACI reconcilia datos espejo y expresa los flujos en una base FOB armonizada. **No equivale a estadísticas CIF oficiales de importación ni al comercio de servicios.**

## Paso A: descargar y preparar UNA VEZ (no durante la clase)

1. Desde CEPII descargar la versión **HS22 V202601** (contiene 2022, 2023 y 2024).
2. Guardar el ZIP como `data/raw/BACI_HS22_V202601.zip`. No subir el ZIP global a GitHub.
3. En RStudio local, desde la raíz de este proyecto, ejecutar:

```r
source("R/00_instalar_paquetes.R")  # una vez por entorno
source("R/06_preparar_baci_argentina.R")
```

El script lee los datos globales por **bloques de 100.000 filas**, conserva filas donde Argentina exporta (`i == ARG`) o importa (`j == ARG`) y produce estos tres archivos en `data/`:

- `baci_argentina_HS22_2022_2024_V202601.csv`: flujos argentinos de 2022, 2023, 2024.
- `baci_paises_V202601.csv`: código numérico, nombre y ISO3 de los socios.
- `baci_productos_HS22_V202601.csv`: código HS6 y descripción oficial.

**Posit Cloud:** no hace falta subir el ZIP mundial. Copiar estos **tres CSV derivados** a `data/` del proyecto o al repositorio GitHub si se decide compartirlos. Se mantienen los mismos paquetes del caso Banco Mundial: `readr`, `dplyr`, `ggplot2`, `maps`, `countrycode` (y `WDI` ya usado por el otro módulo). No requiere `sf`, `terra`, `plotly` ni `data.table`.

## Paso B: demostración con datos previamente preparados

```r
source("ejecutar_baci_argentina.R", encoding = "UTF-8")
```

O mostrar poco a poco `R/07_eda_baci_argentina.R` y `R/08_series_temporales_baci.R`. En la consola aparecen tablas numeradas: calidad de datos, totales, socios, HS2, HS6 y composición anual. **Solo se escriben imágenes PNG en `output/`.**

## Archivos de figuras

| Archivo | Qué explica |
|---|---|
| `baci_01_destinos_2024.png` | Top de destinos de exportación |
| `baci_02_origenes_2024.png` | Top de orígenes de importación |
| `baci_03_capitulos_hs2.png` | Valor exportado por capítulos HS2 |
| `baci_04_productos_hs6.png` | Productos HS6 más exportados |
| `baci_05_barras_100_hs2.png` | Barras de composición al 100% por dirección |
| `baci_06_boxplot.png` | Mediana, cuartiles y extremos de los valores por flujo |
| `baci_07_densidad.png` | Forma de la distribución de log10(valor) |
| `baci_08_scatter_cantidad_valor.png` | Cantidad versus valor (ambos ejes logarítmicos) |
| `baci_09_mapa_destinos.png` | Mapa de socios destino |
| `baci_10_mapa_origenes.png` | Mapa de socios origen |
| `baci_11_heatmap_hs2.png` | Porcentajes de los principales capítulos HS2 |
| `baci_12_area_100_2022_2024.png` | Área apilada al 100%, 2022–2024 |
| `baci_13_area_valores_2022_2024.png` | Área apilada por valor, 2022–2024 |

## Dos áreas apiladas: ¿cuál conviene mostrar?

El **área al 100%** permite analizar si la estructura por HS2 se modifica, aunque cambie el total comercial. El **área en niveles** muestra contribuciones al valor total y permite ver crecimiento o caída nominal (sin ajustar por inflación). Solamente disponemos de **tres observaciones anuales**: no hay datos mensuales ni evidencia suficiente para interpretar ciclos o tendencias sostenidas. No interpolamos datos faltantes.

## Comprobaciones y transparencia

- El código `k` se lee como texto para evitar perder ceros iniciales.
- Se comprueban años, valores, claves duplicadas y si cada fila involucra a Argentina.
- Se preservan cantidades faltantes: los `NA` no se convierten en 0.
- Las descripciones HS6 se unen con el diccionario oficial; no se inventan etiquetas.
- El mapa usa colores logarítmicos. Gris significa que no encontramos un flujo positivo o no logramos relacionar el código con un país del mapa.
- Los números de BACI no deben mezclarse sin aclaración con World Bank WDI (bienes y servicios) o con el Observatorio de Rosario.

**Licencia:** Etalab Open Licence 2.0; la fuente debe atribuirse como CEPII BACI HS22 V202601. Metodología: Gaulier y Zignago (2010), CEPII WP 2010-23. CEPII advierte que valores recientes pueden revisarse en publicaciones futuras y recomienda no mezclar versiones.

**Nota de honestidad:** Este paquete entrega el procesamiento reproducible, pero no aporta los CSV ni gráficos BACI reales hasta que se descargue el material oficial. No se han inventado resultados. Después de preparar el recorte y ejecutar el script, se pueden agregar los tres CSV pequeños y las 13 figuras a GitHub para una ejecución directa en Posit Cloud.

## Actualizar el PDF de las diapositivas con las figuras reales

Después de generar las imágenes BACI, ejecutar `source("copiar_figuras_a_slides.R")`. Así se copian los PNG de `output/` a `slides/figuras/`. Luego compilar `slides/Exportar_con_exito_BACI.tex` localmente o en Overleaf y guardar el resultado como `slides/Exportar_con_éxito.pdf`. Las diapositivas mostrarán automáticamente los gráficos reales en lugar de las actividades metodológicas preliminares.
