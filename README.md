<div align="center">

# 📊 Dashboard Comercial Interactivo — NOVA (2022–2025)

**Evolución de ventas, operaciones, ticket promedio y rentabilidad por tienda (P1, P2 y P3)**

[![R](https://img.shields.io/badge/R-4.6.2-276DC3?style=for-the-badge&logo=r&logoColor=white)](https://www.r-project.org/)
[![Shiny](https://img.shields.io/badge/Shiny-Dashboard-3498DB?style=for-the-badge&logo=rstudio&logoColor=white)](https://anvirfa.shinyapps.io/dashboard-nova/)
[![Plotly](https://img.shields.io/badge/Plotly-Interactivo-3F4F75?style=for-the-badge&logo=plotly&logoColor=white)](https://plotly.com/r/)
[![RPubs](https://img.shields.io/badge/RPubs-Informe%20y%20Slides-75AADB?style=for-the-badge&logo=bookstack&logoColor=white)](https://rpubs.com/anvirfa/dashboard-nova)

</div>

---

## 1. Presentación

- **Título del proyecto:** Dashboard interactivo para el análisis comercial de NOVA: evolución de ventas, operaciones, ticket promedio y rentabilidad (2022–2025)
- **Asignatura:** Herramientas Informáticas I
- **Programa:** Maestría en Economía — Especialización en Data Analytics (Universidad Continental)
- **Docente:** Prof. Joel Turco Quinto
- **Fecha de entrega:** 03/12/2026

**Equipo de trabajo (participación activa):**

| Integrantes |
| :--- |
| Campos Lopez-Reyna Omar |
| Flores Angeles Angela Virginia |
| Garay Barboza Jhan |
| Papel Alvarez Pilares |
| Perez Orihuela Sergio Rene |

---

## 2. Objetivos del proyecto

### 2.1 Objetivo general

Desarrollar un dashboard interactivo en **R Shiny** que responda diez preguntas de análisis comercial de la empresa **NOVA** a partir de su base de datos de ventas mensuales del periodo **2022–2025**, integrando la manipulación y validación de datos, la visualización interactiva y el análisis estadístico para apoyar la toma de decisiones comerciales basada en evidencia.

### 2.2 Objetivos específicos

- Analizar la evolución de las ventas anuales por tienda y determinar el año de mayor crecimiento interanual.
- Examinar el comportamiento de la cantidad de operaciones y del ticket promedio anual y mensual, identificando los meses con mayores y menores tickets.
- Evaluar la evolución de la utilidad bruta y del porcentaje de margen bruto de la empresa por tienda y a nivel consolidado.
- Determinar la relación entre el ticket promedio y las ventas (correlación de Pearson y modelo MCO), identificar los meses con mejores resultados comerciales y verificar si el crecimiento en ventas estuvo acompañado de mayor rentabilidad.

### 2.3 Enlaces del proyecto

| Recurso | Plataforma | Enlace directo |
| :--- | :--- | :---: |
| 💻 **Repositorio de código** | GitHub | [https://github.com/anvirfa/dashboard-nova](https://github.com/anvirfa/dashboard-nova) |
| 🚀 **Dashboard interactivo** | shinyapps.io | [https://anvirfa.shinyapps.io/dashboard-nova/](https://anvirfa.shinyapps.io/dashboard-nova/) |
| 📄 **Informe técnico** | RPubs | [https://rpubs.com/anvirfa/dashboard-nova](https://rpubs.com/anvirfa/dashboard-nova) |
| 📽️ **Presentación ejecutiva** | RPubs | [https://rpubs.com/anvirfa/presentacion-nova](https://rpubs.com/anvirfa/presentacion-nova) |
| 🎬 **Video del proyecto** | YouTube | [https://www.youtube.com/watch?v=Qp-hM2NmhRc](https://www.youtube.com/watch?v=Qp-hM2NmhRc) |

---

## 3. Características de la base de datos usada

### 3.1 Descripción general

La base de datos **DATA VENTAS** (`data_ventas.xlsx`, hoja `Hoja1`) reúne el registro mensual de operaciones comerciales de las tres tiendas de NOVA:

| Ventas Acumuladas (2022–2025) | Operaciones Totales | Margen Bruto Global | Cobertura de Datos |
| :---: | :---: | :---: | :---: |
| **S/ 42'775,808.09** | **1'589,568** | **26.62 %** | **144 registros · 3 tiendas (P1, P2, P3) · 48 meses c/u** |

### 3.2 Variables

| Variable | Descripción | Tipo |
| :--- | :--- | :--- |
| `Tienda` | Identificador de la tienda (`P1`, `P2`, `P3`) | Carácter |
| `Año` | Año de la observación (`2022`–`2025`) | Numérica entera |
| `Mes` | Mes de la observación (`ENERO` a `DICIEMBRE`, ordenado cronológicamente) | Factor / Carácter |
| `Cantidad` | Número de operaciones de venta del mes | Numérica entera |
| `Monto` | Monto total de ventas del mes (S/) | Numérica |
| `Utilidada_bruta` | Utilidad bruta del mes (S/) *(ver nota de calidad)* | Numérica |
| `Porcentaje` | Margen bruto del mes (`Utilidad bruta / Monto`) | Numérica |
| `Ticket` | Ticket promedio del mes (`Monto / Cantidad`) | Numérica |

### 3.3 Calidad de datos, limpieza y validaciones implementadas en `app.R`

Al cargar la base de datos, `app.R` aplica automáticamente controles de limpieza e integridad antes de renderizar la interfaz:

1. **Normalización de nombres y meses:** se eliminan espacios sobrantes en los encabezados (`trimws`, corrigiendo el espacio final en `Cantidad`) y se convierte `Mes` en un factor ordenado de `ENERO` a `DICIEMBRE` (incluyendo `SETIEMBRE`).
2. **Validación estructural automática (`stopifnot`):** la app verifica al iniciar que la tabla no esté vacía, que no existan registros duplicados por clave única (`Tienda + Año + Mes`), que `Monto` no contenga valores nulos ni negativos y que `Cantidad` sea estrictamente mayor a cero.
3. **Observaciones documentadas en la fuente:** se mantiene controlado el nombre original `Utilidada_bruta` y se documenta en el Anexo B la revisión metodológica de los registros de la tienda `P3` frente a la columna `Porcentaje` (promedio `26.34 %`).

---

## 4. Descripción del dashboard (`app.R`)

### 4.1 Vista previa de la interfaz

<div align="center">
  <img src="captura1.png" alt="Vista principal del Dashboard Comercial NOVA" width="95%" />
  <br />
  <em>Interfaz principal del dashboard en R Shiny: menú de cinco pestañas, filtros dinámicos, guía rápida de uso y tarjetas KPI superiores.</em>
</div>

### 4.2 Arquitectura, KPIs y funcionalidades interactivas

El tablero está desarrollado en **R** con `shiny` y `shinydashboard` (`skin = "yellow"`), paleta fija por tienda (`P1`, `P2`, `P3` y consolidado `General`), gráficos dinámicos en `ggplot2` + `plotly` y cálculos ponderados reactivos:

- **Barra lateral interactiva:**
  - Navegación en **5 pestañas temáticas**.
  - **Filtros dinámicos:** selector desplegable de tienda (`Todas`, `P1`, `P2`, `P3`) y casillas múltiples de años (`2022` a `2025`).
  - **Guía rápida de uso:** bloque instructivo integrado para explicar el uso de filtros, *tooltips*, aislamiento de tiendas desde la leyenda y requisito de al menos 2 años en gráficos de tendencia.
- **4 Tarjetas KPI reactivas (parte superior):**
  1. **Ventas Totales Acumuladas (S/)**
  2. **Mayor Crecimiento Anual (%)** *(con el año pico del rango filtrado)*
  3. **Ticket Promedio General (S/)** *(ponderado: `Monto total / Cantidad total`)*
  4. **Margen Bruto Global (%)** *(ponderado: `Utilidad Bruta total / Monto total`)*
- **Validaciones en tiempo real (`validate` / `need`):** mensajes claros en pantalla cuando el usuario selecciona menos de 2 años en series comparativas (Preguntas 2 y 7), menos de 3 registros en correlación (Pregunta 8) o menos de 10 observaciones mensuales en el modelo MCO (Pestaña 5).

### 4.3 Estructura por pestañas, preguntas guía y principales hallazgos

| Pestaña en `app.R` | Módulo / Pregunta | Visualización implementada | Hallazgo principal (2022–2025) |
| :--- | :--- | :--- | :--- |
| **1. Resumen y Evolución Anual** | **P1.** Ventas anuales | Barras agrupadas anuales por tienda (`ggplotly`) | Pasaron de **S/ 9.50M** (2022) a **S/ 11.56M** (2025), con baja en 2024 (**S/ 10.49M**). **P2** concentra el **76.6 %**. |
| | **P2.** Mayor crecimiento | Barras agrupadas de variación % por tienda y **General** | **2023** lideró con **+18.28 %** (`P1: +23.66 %`, `P2: +18.18 %`, `P3: +4.61 %`); 2024 cayó `-6.67 %` y 2025 subió `+10.22 %`. |
| | **P3.** Cantidad de operaciones | Líneas anuales con etiquetas dinámicas por tienda | Crecieron de **367,306** (2022) a **414,223** (2025), un alza acumulada de **+12.77 %**. |
| | **P4.** Ticket promedio anual | Líneas anuales de ticket ponderado por tienda | Subió de **S/ 25.86** (2022) a **S/ 27.90** (2025), con avance acumulado de **+7.89 %**. |
| **2. Estacionalidad y Tickets** | **P5.** Ticket promedio mensual | Líneas mensuales por tienda con máximos y mínimos | Mayores tickets en **marzo** (**S/ 55.08**) y **febrero** (**S/ 47.30**); menores en **julio** (**S/ 19.95**), **junio** (**S/ 19.96**) y **noviembre** (**S/ 20.14**). |
| **3. Rentabilidad y Margen** | **P6.** Utilidad bruta anual | Barras agrupadas por tienda y consolidado **General** | Pasó de **S/ 2.60M** (2022) a un máximo histórico de **S/ 3.18M** en 2025. |
| | **P7.** Margen bruto (%) | Líneas anuales por tienda con etiquetas anti-solape | Promedio ponderado de **26.62 %** (`P1: 25.93 %`, `P2: 27.47 %`, `P3: 26.34 %`), llegando a **27.51 %** en 2025. |
| **4. Correlaciones y Desempeño** | **P8.** Ticket vs. ventas | Dispersión con ajuste lineal MCO y correlación de Pearson (`r`) | Relación descriptiva positiva: cada **S/ 1** extra en ticket se asocia con **+S/ 14,227.13** en ventas mensuales (`R² = 0.35`, no causal). |
| | **P9.** Mejores meses | Barras agrupadas mensuales: Ventas vs. Utilidad Bruta | **Marzo** lidera ventas (**S/ 9.79M**) y utilidad (**S/ 2.47M**); **diciembre** obtiene el mayor margen (**33.65 %**). |
| | **Análisis Extra.** Ventas por mes y tienda | Barras agrupadas mensuales por tienda (`P1`, `P2`, `P3`) | Evidencia el dominio mensual de **P2**, destacando el pico estacional de marzo (**S/ 7.6M**). |
| | **P10.** Ventas vs. rentabilidad | Gráfico combinado de doble eje (barras ventas + línea margen %) | En 2023 crecieron las ventas pero bajó el margen (`25.31 %`); solo en **2025** mejoraron ambos a la vez (`+10.22 %` y `27.51 %`). |
| **5. Resumen y Modelo Estadístico** | **Tabla y MCO** | Tabla ponderada por Tienda y Año + salida `summary(lm)` | Permite auditar indicadores agregados y recalcular el modelo `Monto ~ Ticket` según los filtros activos. |

### 4.4 Detalles técnicos y cómo ejecutar localmente

- **Lenguaje y entorno:** R 4.6.2 y RStudio.
- **Paquetes utilizados en `app.R`:** `shiny`, `shinydashboard`, `readxl`, `dplyr`, `ggplot2`, `plotly`, `scales`, `stringi`, `stringr` (y `rsconnect` para el despliegue en shinyapps.io).

**Estructura del repositorio:**

```text
dashboard-nova/
├── app.R                 # Aplicación completa R Shiny (UI + Server)
├── data_ventas.xlsx      # Base de datos comercial mensual (2022–2025)
├── informe.Rmd           # Informe técnico reproducible en R Markdown
├── captura1.png          # Captura de pantalla de la interfaz principal
└── README.md             # Documentación del repositorio
```

**Pasos para ejecutar en local:**

1. Clonar el repositorio:
   ```bash
   git clone [https://github.com/anvirfa/dashboard-nova.git](https://github.com/anvirfa/dashboard-nova.git)
   cd dashboard-nova
   ```
2. Instalar los paquetes requeridos (una sola vez en R):
   ```r
   install.packages(c(
     "shiny", "shinydashboard", "readxl", "dplyr",
     "ggplot2", "plotly", "scales", "stringi", "stringr"
   ))
   ```
3. Ejecutar la aplicación (asegurándose de mantener `data_ventas.xlsx` en la misma carpeta):
   ```r
   shiny::runApp("app.R")
   ```

---

## 5. Conclusiones

### 5.1 Bondades del proyecto

- Consolida en una sola aplicación web las diez preguntas de análisis comercial de NOVA más un comparativo mensual por tienda, facilitando la exploración de 48 meses de operación sin requerir programación.
- Identifica patrones accionables de negocio: fuerte estacionalidad en campaña escolar (febrero–marzo), repunte de margen en diciembre y alta concentración de ingresos en la tienda **P2** (`76.6 %`).
- Integra estadística descriptiva y modelado MCO directamente sobre indicadores ponderados, comprobando que crecer en ventas no siempre garantiza mayor margen.
- La integración **R Shiny + GitHub + shinyapps.io + RPubs** asegura reproducibilidad, control de versiones y acceso público al producto final.

### 5.2 Limitaciones

- La información cubre el periodo 2022–2025 a nivel mensual agregado, sin desglose por categoría de producto, canal o cliente; además, el modelo MCO expresa una asociación lineal descriptiva y no causal.
- El plan gratuito de `shinyapps.io` presenta límites en horas activas mensuales y concurrencia simultánea.

### 5.3 Futuras mejoras

- Incorporar variables de mayor granularidad (líneas de producto, costos detallados y canales de venta) junto con series históricas más extensas.
- Integrar módulos de pronóstico de demanda (con `forecast` o `prophet`) y alertas tempranas ante caídas de margen.
- Añadir exportación directa de tablas y reportes filtrados en CSV/Excel desde el propio tablero.

---

## 6. Referencias bibliográficas

<details>
<summary><strong>Ver referencias completas (formato APA)</strong></summary>

<br />

- Chang, W., Cheng, J., Allaire, J. J., Sievert, C., Schloerke, B., Xie, Y., Allen, J., McPherson, J., Dipert, A. y Borges, B. (2024). *shiny: Web Application Framework for R* [Paquete de R]. https://CRAN.R-project.org/package=shiny
- Few, S. (2006). *Information Dashboard Design: The Effective Visual Communication of Data*. O'Reilly Media.
- Sievert, C. (2020). *Interactive Web-Based Data Visualization with R, plotly, and shiny*. Chapman and Hall/CRC. https://plotly-r.com
- Wickham, H. (2016). *ggplot2: Elegant Graphics for Data Analysis*. Springer. https://ggplot2.tidyverse.org
- Wickham, H. y Bryan, J. (2023). *readxl: Read Excel Files* [Paquete de R]. https://CRAN.R-project.org/package=readxl
- Wickham, H., François, R., Henry, L., Müller, K. y Vaughan, D. (2023). *dplyr: A Grammar of Data Manipulation* [Paquete de R]. https://CRAN.R-project.org/package=dplyr

</details>

---

## 7. Anexos

- **Anexo A — Código fuente:** aplicación completa en [`app.R`](https://github.com/anvirfa/dashboard-nova/blob/main/app.R).
- **Anexo B — Diccionario y control de calidad:** registro de limpieza de encabezados (`Cantidad`), manejo de `Utilidada_bruta` y validación metodológica de la tienda `P3` respecto a la columna `Porcentaje`.
- **Anexo C — Trabajo colaborativo:** historial de confirmaciones (*commits*) y seguimiento de entregables en este repositorio.
