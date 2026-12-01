# Exportar con éxito: análisis de datos e inteligencia comercial con R

**Seminario UAI · Let's Talk — 3 de diciembre de 2026**  
**Expositor:** Brian Daniel Bernhardt  
**Modalidad:** demostración de R/RStudio, orientada a estudiantes de comercio internacional.

Este repositorio acompaña la charla *«Exportar con éxito: la importancia de la correcta gestión de los datos. Análisis de casos»*. El caso principal utiliza los **World Development Indicators del Banco Mundial (2023)** para realizar análisis exploratorio (EDA), gráficos, mapas y segmentación de países con **K-means**. El código y los comentarios están en español. **Nuevo módulo BACI (CEPII): comercio bilateral de mercancías de Argentina en 2022–2024**, con barras, HS2/HS6, boxplot, densidad, scatter, mapas y áreas apiladas.

## Cómo reproducir el caso principal

1. Instalar primero [R](https://cran.r-project.org/) y después [RStudio Desktop](https://posit.co/download/rstudio-desktop/).
2. Descargar este repositorio en ZIP o clonarlo. Abrir **`Seminario_UAI_2026.Rproj`** en RStudio.
3. En la consola, ejecutar:

```r
source("R/00_instalar_paquetes.R", encoding = "UTF-8")
source("ejecutar_banco_mundial.R", encoding = "UTF-8")
source("validar_resultados.R", encoding = "UTF-8")
```

El archivo **`data/banco_mundial_2023.csv` ya está incluido**, por lo que no se necesita volver a descargarlo para reproducir los resultados. El script de descarga reutiliza esta copia salvo que se defina `ACTUALIZAR_BM <- TRUE` en R. La instalación de paquetes sí requiere conexión a internet.

El caso principal produce **13 figuras PNG** en `output/`, que también se incluyen aquí. **No se guardan tablas en `output/`**: los resultados tabulares se muestran en consola.

Para enseñar o aprender paso a paso, abrir los scripts de `R/` y ejecutar bloques en orden (Ctrl+Enter en Windows/Linux, Cmd+Enter en macOS).

## BACI Argentina — análisis del comercio bilateral por producto

El módulo BACI es **adicional** y usa el mismo entorno de paquetes que el Banco Mundial. Para reproducirlo, descargar una sola vez el ZIP oficial de **CEPII BACI HS22 V202601** (2022–2024) y generar un CSV reducido que solo incluye Argentina. Los originales mundiales son muy grandes; la preparación se hace fuera de clase, preferiblemente en un equipo local, no en Posit Cloud.

```r
source("R/06_preparar_baci_argentina.R")  # PREPARACIÓN única, requiere ZIP CEPII
source("ejecutar_baci_argentina.R")        # EDA 2024 + área temporal 2022-2024
```

El **script didáctico** está en `R/07_eda_baci_argentina.R` (limpieza, tablas, barras, HS2, HS6, boxplot, densidad, scatter, mapas). `R/08_series_temporales_baci.R` añade dos gráficos: **área apilada al 100%** y **área apilada en millones USD**. En total genera 13 PNG nuevos, todos en `output/`.

**Importante:** el ZIP de GitHub que se entrega ahora NO contiene cifras inventadas de BACI. Debes preparar el recorte oficial de 2022–2024; después se pueden añadir los tres CSV reducidos a `data/` y las figuras generadas a `output/`, para que el alumnado ejecute BACI sin descargar el ZIP global. Ver [instrucciones completas](docs/BACI_INSTRUCCIONES.md).

## Contenido del proyecto

| Carpeta o archivo | Contenido |
|---|---|
| `R/01_descargar_banco_mundial.R` | Indicadores oficiales WDI y copia local. |
| `R/02_introduccion_y_exploracion.R` | Exploración inicial de un dataset. |
| `R/03_eda_banco_mundial.R` | Disponibilidad, histogramas, importaciones totales, correlaciones y mapa coroplético. |
| `R/04_clustering_banco_mundial.R` | Estandarización, método del codo, K-means, PCA, biplot, códigos ISO2 y mapa de clusters. |
| `R/05_rosario_opcional.R` | Código del ejemplo complementario del Observatorio, condicionado a acceso autorizado a los datos. |
| `R/06_preparar_baci_argentina.R` | Extractor por bloques desde el ZIP oficial de BACI 2022-2024. |
| `R/07_eda_baci_argentina.R` | EDA comercial, HS2/HS6, tablas, boxplot, densidad, scatter y mapas. |
| `R/08_series_temporales_baci.R` | 2 gráficos stacked area con datos anuales (2022-2024). |
| `ejecutar_baci_argentina.R` | Ejecuta el EDA y las series temporales BACI. |
| `ejecutar_todo.R` | Ejecuta Banco Mundial y BACI si su recorte está disponible. |
| `data/banco_mundial_2023.csv` | Datos WDI de 2023 utilizados en el seminario. |
| `output/` | Las 13 imágenes del Banco Mundial. |
| `slides/` | Carpeta prevista para el PDF de la presentación. |
| `docs/` | Diccionario de variables y guion docente. |
| `validar_resultados.R` | Comprobación básica de datos y figuras. |

## Presentación

Se incluye el PDF actualizado en `slides/Exportar_con_éxito.pdf` (mismo nombre que la presentación ya enlazada desde la web) y su fuente LaTeX `slides/Exportar_con_exito_BACI.tex`, con nuevas secciones sobre BACI. Las figuras BACI aparecerán en las diapositivas al generarlas y recompilar el `.tex`. **Antes de publicarlo**, verificar que está permitido difundir las figuras basadas en datos del Observatorio de Exportaciones de Rosario que aparecen en el caso opcional.

## Caso adicional: Aduana de Rosario

El ejercicio sobre registros de agosto de 2025 es **opcional**. Su CSV no está incluido ni autorizado para redistribución pública en este repositorio. Para ejecutarlo, se necesita disponer legítimamente de `data/rosario_agosto_2025_demo.csv` y consultar las variables descritas en `docs/diccionario_variables.md`. No debe confundirse el registro de la *Aduana de Rosario* con todo el movimiento físico del *Puerto de Rosario*. Los estados administrativos y los criterios de cálculo de valores FOB deben validarse antes de formular conclusiones oficiales.

## Interpretación y limitaciones

- El ranking de importaciones utiliza **importaciones de bienes y servicios en USD corrientes** (`NE.IMP.GNFS.CD`): no mide demanda por un producto particular.
- El clustering se ajusta sobre cuatro variables transformadas y estandarizadas; `k = 3` se adopta con finalidad didáctica, no como un número óptimo demostrado.
- PCA proyecta los resultados a dos dimensiones **para visualizarlos**, no se utiliza para calcular los grupos.
- La similitud económica no equivale por sí sola a atractivo comercial: hacen falta indicadores sectoriales, restricciones, aranceles y logística.
- Los indicadores del Banco Mundial pueden ser revisados; conservar el CSV de esta versión permite reproducir los resultados trabajados.

**Fuentes:** [CEPII — BACI](https://www.cepii.fr/CEPII/en/bdd_modele/bdd_modele_item.asp?id=37) (HS22 V202601, Etalab 2.0), [World Bank — World Development Indicators](https://databank.worldbank.org/source/world-development-indicators) y cartografía del paquete R `maps`.

**Derechos y licencias:** no se asigna por defecto una licencia de reutilización al código. Los datos y gráficos derivados de terceros pueden estar sujetos a condiciones de uso independientes. Se recomienda establecer una licencia de software una vez decidido cómo compartir los scripts.


### Actualizar las diapositivas con gráficos BACI reales

El PDF de este ZIP incluye **diapositivas explicativas para BACI**, pero no figuras basadas en datos que todavía no descargamos. Al ejecutar los scripts, ejecutar `source("copiar_figuras_a_slides.R")` para copiar las imágenes a `slides/figuras/`, y compilar `Exportar_con_exito_BACI.tex` desde `slides/` (dos pasadas de pdfLaTeX). El PDF recompilado insertará las figuras reales automáticamente. Si no existen, muestra instrucciones metodológicas, no gráficos inventados.

El PDF resultante debe subirse a GitHub **con el mismo nombre que el PDF anterior**: `slides/Exportar_con_éxito.pdf`, para preservar el enlace de tu sitio personal.
