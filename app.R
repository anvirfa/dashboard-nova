library(shiny)
library(shinydashboard)
library(readxl)
library(dplyr)
library(ggplot2)
library(plotly)
library(scales)
library(stringi)
library(stringr)

# ==============================================================================
# 1. CARGA, LIMPIEZA Y VALIDACIÓN DE DATOS
# ==============================================================================
# 'data_ventas.xlsx' debe estar en la misma ruta de la carpeta del proyecto por ejemplo (C:/pac_panita)
datos <- read_excel("data_ventas.xlsx", sheet = "Hoja1")
names(datos) <- trimws(names(datos))

# Meses en orden cronologico
orden_meses <- c("ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO",
                 "JULIO", "AGOSTO", "SETIEMBRE", "OCTUBRE", "NOVIEMBRE", "DICIEMBRE")

datos <- datos %>%
  mutate(
    Mes = factor(toupper(trimws(Mes)), levels = orden_meses),
    Año = as.integer(Año),
    Tienda = as.character(Tienda)
  )


# Validación de la base e identificador de la tienda (Tienda + Año + Mes)
duplicados <- datos %>% count(Tienda, Año, Mes) %>% filter(n > 1)
stopifnot(
  nrow(datos) > 0,
  nrow(duplicados) == 0,
  !anyNA(datos$Monto),
  all(datos$Monto >= 0),
  all(datos$Cantidad > 0)
)

# Paleta de colores fija por local
colores_tienda <- c("P1" = "#F8766D", "P2" = "#00BA38", "P3" = "#619CFF")

# ==============================================================================
# 2. INTERFAZ DE USUARIO (UI)
# ==============================================================================
ui <- dashboardPage(
  skin = "yellow",
  dashboardHeader(title = "Dashboard Comercial - NOVA ", titleWidth = 300),
  
  dashboardSidebar(
    width = 300,
    sidebarMenu(
      menuItem("Resumen y Evolución Anual", tabName = "anual", icon = icon("chart-line")),
      menuItem("Estacionalidad y Tickets", tabName = "mensual", icon = icon("calendar-alt")),
      menuItem("Rentabilidad y Margen", tabName = "rentabilidad", icon = icon("coins")),
      menuItem("Correlaciones y Desempeño", tabName = "relaciones", icon = icon("project-diagram")),
      menuItem("Resumen y Modelo Estadístico", tabName = "modelo", icon = icon("calculator"))
    ),
    hr(),
    h4("  Filtros Interactivos", style = "padding-left: 15px; font-weight: bold;"),
    selectInput(
      inputId = "filtro_tienda",
      label = "Seleccionar Tienda:",
      choices = c("Todas" = "TODAS", sort(unique(datos$Tienda))),
      selected = "TODAS"
    ),
    checkboxGroupInput(
      inputId = "filtro_anio",
      label = "Seleccionar Años:",
      choices = sort(unique(datos$Año)),
      selected = sort(unique(datos$Año))
    ),
    
    hr(style = "border-color: #3d4f58; margin: 15px 15px 12px 15px;"),
    div(
      style = paste(
        "padding: 12px 14px;",
        "margin: 0 12px 15px 12px;",
        "background-color: rgba(255, 255, 255, 0.05);",
        "border-left: 3px solid #f39c12;",
        "border-radius: 4px;",
        "color: #d2d6de;",
        "font-size: 12px;",
        "line-height: 1.45;",
        "white-space: normal;"
      ),
      tags$p(
        style = "margin: 0 0 8px 0; font-weight: bold; color: #ffffff; font-size: 13px;",
        icon("lightbulb"), " Guía rápida de uso"
      ),
      tags$ul(
        style = "padding-left: 16px; margin: 0;",
        tags$li(
          style = "margin-bottom: 6px;",
          tags$b("Filtros:"), " combina tiendas y años para actualizar todos los gráficos y KPIs al instante."
        ),
        tags$li(
          style = "margin-bottom: 6px;",
          tags$b("Detalle:"), " pasa el cursor sobre barras o puntos para ver los montos exactos."
        ),
        tags$li(
          style = "margin-bottom: 6px;",
          tags$b("Leyendas:"), " haz clic en P1, P2 o P3 dentro de cualquier gráfico para ocultar o aislar una tienda."
        ),
        tags$li(
          tags$b("Tendencias:"), " mantén al menos 2 años marcados para visualizar los gráficos de evolución."
        )
      )
    )
  ),
  
  
  
  dashboardBody(
    # Tarjetas KPI globales en la parte superior
    fluidRow(
      valueBoxOutput("kpi_ventas", width = 3),
      valueBoxOutput("kpi_crecimiento", width = 3),
      valueBoxOutput("kpi_ticket", width = 3),
      valueBoxOutput("kpi_margen", width = 3)
    ),
    
    tabItems(
      # ------------------------------------------------------------------------
      # PESTAÑA 1: PREGUNTAS GUÍAS 1, 2, 3 Y 4
      # ------------------------------------------------------------------------
      tabItem(
        tabName = "anual",
        fluidRow(
          box(
            title = "1. Evolución de Ventas Anuales (S/) en las Tiendas de la empresa Nova",
            status = "primary", solidHeader = TRUE, width = 6,
            plotlyOutput("plot_q1_ventas", height = 300),
            footer = textOutput("txt_q1")
          ),
          box(
            title = "2. Crecimiento Interanual en Ventas (Variación %) por Tienda y General",
            status = "success", solidHeader = TRUE, width = 6,
            plotlyOutput("plot_q2_crecimiento", height = 300),
            footer = textOutput("txt_q2")
          )
        ),
        fluidRow(
          box(
            title = "3. Evolución de Cantidad de Operaciones en las Tiendas de la empresa Nova",
            status = "info", solidHeader = TRUE, width = 6,
            plotlyOutput("plot_q3_cantidad", height = 300),
            footer = textOutput("txt_q3")
          ),
          box(
            title = "4. Evolución del Ticket Promedio Anual (S/) en las Tiendas de la empresa Nova",
            status = "warning", solidHeader = TRUE, width = 6,
            plotlyOutput("plot_q4_ticket_anual", height = 300),
            footer = textOutput("txt_q4")
          )
        )
      ),
      
      # ------------------------------------------------------------------------
      # PESTAÑA 2: PREGUNTA GUÍA 5
      # ------------------------------------------------------------------------
      tabItem(
        tabName = "mensual",
        fluidRow(
          box(
            title = "5. Ticket Promedio Mensual durante el periodo seleccionado (Identificación de Máximos y Mínimos)",
            status = "warning", solidHeader = TRUE, width = 12,
            plotlyOutput("plot_q5_ticket_mensual", height = 420),
            footer = textOutput("txt_q5")
          )
        )
      ),
      
      # ------------------------------------------------------------------------
      # PESTAÑA 3: PREGUNTAS GUÍAS 6 Y 7
      # ------------------------------------------------------------------------
      tabItem(
        tabName = "rentabilidad",
        fluidRow(
          box(
            title = "6. Evolución de la Utilidad Bruta Anual por tienda",
            status = "success", solidHeader = TRUE, width = 6,
            plotlyOutput("plot_q6_utilidad", height = 350),
            footer = textOutput("txt_q6")
          ),
          box(
            title = "7. Porcentaje de Margen Bruto Anual (Utilidad Bruta / Ventas) por tienda",
            status = "primary", solidHeader = TRUE, width = 6,
            plotlyOutput("plot_q7_margen", height = 350),
            footer = textOutput("txt_q7")
          )
        )
      ),
      
      # ------------------------------------------------------------------------
      # PESTAÑA 4: PREGUNTAS GUÍAS 8, 9 Y 10
      # ------------------------------------------------------------------------
      tabItem(
        tabName = "relaciones",
        fluidRow(
          box(
            title = "8. Relación entre Ticket Promedio (S/) y Monto de Ventas (S/) (Correlación), durante el periodo seleccionado",
            status = "info", solidHeader = TRUE, width = 6,
            plotlyOutput("plot_q8_correlacion", height = 330),
            footer = textOutput("txt_q8")
          ),
          box(
            title = "10. Crecimiento de Ventas vs. Rentabilidad (Margen Bruto %)",
            status = "danger", solidHeader = TRUE, width = 6,
            plotlyOutput("plot_q10_ventas_margen", height = 330),
            footer = textOutput("txt_q10")
          )
        ),
        fluidRow(
          box(
            title = "9. Desempeño Comercial por Mes (Ventas vs. Utilidad Bruta) durante el periodo seleccionado",
            status = "primary", solidHeader = TRUE, width = 12,
            plotlyOutput("plot_q9_mejores_meses", height = 350),
            footer = textOutput("txt_q9")
          )
      ),
      
      fluidRow(
        box(
          title = "Análisis Extra. Comparativo de ventas (S/) por meses durante el periodo seleccionado",
          status = "primary", solidHeader = TRUE, width = 12,
          plotlyOutput("plot_q9_ventas_mes_tienda", height = 350)
        )
      )  
    ),
      
      # ------------------------------------------------------------------------
      # PESTAÑA 5: TABLA RESUMEN Y MODELO ESTADÍSTICO (MCO)
      # ------------------------------------------------------------------------
      tabItem(
        tabName = "modelo",
        fluidRow(
          box(
            title = "Resumen Descriptivo por Tienda y Año (Indicadores Ponderados)",
            status = "primary", solidHeader = TRUE, width = 12,
            div(style = "overflow-x: auto;", tableOutput("tabla_resumen")),
            footer = "Nota: el Ticket Promedio se pondera por cantidad de operaciones (Monto total (S)/ Cantidad total) y el Margen Bruto por volumen de ventas (Utilidad Bruta total / Monto total (S/))."
          )
        ),
        fluidRow(
          box(
            title = "Modelo Lineal Descriptivo por MCO: Monto ~ Ticket Promedio",
            status = "info", solidHeader = TRUE, width = 12,
            verbatimTextOutput("ajuste_modelo"),
            footer = textOutput("txt_modelo")
          )
        )
      )
    )
  )
)

# ==============================================================================
# 3. LÓGICA DEL SERVIDOR (SERVER)
# ==============================================================================
server <- function(input, output, session) {
  
  # Datos filtrados reactivamente
  datos_filtrados <- reactive({
    req(input$filtro_anio)
    df <- datos %>% filter(Año %in% input$filtro_anio)
    if (input$filtro_tienda != "TODAS") {
      df <- df %>% filter(Tienda == input$filtro_tienda)
    }
    df
  })
  
  # Resumen agrupado por Año (cálculo ponderado real de Ticket y Margen)
  resumen_anual <- reactive({
    datos_filtrados() %>%
      group_by(Año) %>%
      summarise(
        Monto = sum(Monto, na.rm = TRUE),
        Cantidad = sum(Cantidad, na.rm = TRUE),
        Utilidad = sum(Utilidada_bruta, na.rm = TRUE),
        Ticket_Prom = Monto / Cantidad,
        Margen_Pct = (Utilidad / Monto) * 100,
        .groups = "drop"
      ) %>%
      arrange(Año) %>%
      mutate(
        Var_Ventas_Pct = (Monto - lag(Monto)) / lag(Monto) * 100
      )
  })
  
  # Resumen agrupado por Mes
  resumen_mensual <- reactive({
    datos_filtrados() %>%
      group_by(Mes) %>%
      summarise(
        Monto = sum(Monto, na.rm = TRUE),
        Cantidad = sum(Cantidad, na.rm = TRUE),
        Utilidad = sum(Utilidada_bruta, na.rm = TRUE),
        Ticket_Prom = Monto / Cantidad,
        Margen_Pct = (Utilidad / Monto) * 100,
        .groups = "drop"
      ) %>%
      arrange(Mes)
  })
  
  # Modelo lineal descriptivo (MCO) con validaciones de muestra mínima
  modelo_lm <- reactive({
    df <- datos_filtrados()
    validate(
      need(nrow(df) >= 10, "Seleccione filtros que incluyan al menos 10 observaciones mensuales para estimar el modelo."),
      need(n_distinct(df$Ticket) >= 2, "Se requiere variación en el ticket promedio (S/) para estimar el modelo.")
    )
    lm(Monto ~ Ticket, data = df)
  })
  
  # --- KPIs SUPERIORES ---
  output$kpi_ventas <- renderValueBox({
    total_v <- sum(datos_filtrados()$Monto, na.rm = TRUE)
    valueBox(
      value = dollar(total_v, prefix = "S/ ", big.mark = ","),
      subtitle = "Ventas Totales Acumuladas (S/) durante el periodo seleccionado",
      icon = icon("sack-dollar"),
      color = "blue"
    )
  })
  
  output$kpi_crecimiento <- renderValueBox({
    df <- resumen_anual() %>% filter(!is.na(Var_Ventas_Pct))
    if (nrow(df) > 0) {
      mejor <- df %>% slice_max(Var_Ventas_Pct, n = 1, with_ties = FALSE)
      val <- paste0(round(mejor$Var_Ventas_Pct, 1), "% (", mejor$Año, ")")
    } else {
      val <- "N/A (Seleccione >1 año)"
    }
    valueBox(
      value = val,
      subtitle = "Mayor Crecimiento Anual (%) durante el periodo seleccionado",
      icon = icon("arrow-trend-up"),
      color = "green"
    )
  })
  
  output$kpi_ticket <- renderValueBox({
    df <- datos_filtrados()
    t_prom <- sum(df$Monto, na.rm = TRUE) / sum(df$Cantidad, na.rm = TRUE)
    valueBox(
      value = dollar(t_prom, prefix = "S/ ", accuracy = 0.01),
      subtitle = "Ticket Promedio General (S/) durante el periodo seleccionado",
      icon = icon("receipt"),
      color = "yellow"
    )
  })
  
  output$kpi_margen <- renderValueBox({
    df <- datos_filtrados()
    m_prom <- (sum(df$Utilidada_bruta, na.rm = TRUE) / sum(df$Monto, na.rm = TRUE)) * 100
    valueBox(
      value = paste0(round(m_prom, 2), "%"),
      subtitle = "Margen Bruto Global (%) durante el periodo seleccionado",
      icon = icon("percent"),
      color = "purple"
    )
  })
  
  # --- PREGUNTA 1: EVOLUCIÓN DE VENTAS ANUALES ---
  output$plot_q1_ventas <- renderPlotly({
    df <- datos_filtrados() %>%
      group_by(Año, Tienda) %>%
      summarise(
        Ventas_Anuales = sum(Monto, na.rm = TRUE),
        .groups = "drop"
      )
    
    offset_etiqueta <- max(df$Ventas_Anuales, na.rm = TRUE) * 0.035
    
    p <- ggplot(df, aes(
      x = factor(Año),
      y = Ventas_Anuales,
      fill = Tienda,
      text = paste0(
        "Tienda: ", Tienda, "<br>",
        "Año: ", Año, "<br>",
        "Ventas Anuales: S/ ", scales::comma(round(Ventas_Anuales, 2))
      )
    )) +
      geom_col(
        position = position_dodge(width = 0.75),
        width = 0.65
      ) +
      geom_text(
        aes(
          y = Ventas_Anuales + offset_etiqueta,
          label = paste0("S/ ", round(Ventas_Anuales / 1e6, 1), "M")
        ),
        position = position_dodge(width = 0.75),
        vjust = 0,
        size = 2.8,
        show.legend = FALSE
      ) +
      scale_fill_manual(values = colores_tienda) +
      scale_y_continuous(
        labels = function(x) paste0("S/ ", x / 1e6, "M"),
        expand = expansion(mult = c(0, 0.16))
      ) +
      labs(
        x = "Año",
        y = "Monto de Ventas (S/)",
        fill = "Tienda"
      ) +
      theme_minimal()
    
    ggplotly(p, tooltip = "text") %>%
      layout(
        legend = list(orientation = "h", x = 0.3, y = 1.12),
        margin = list(b = 65)
      )
  })
  
  output$txt_q1 <- renderText({
    df <- resumen_anual()
    if (nrow(df) == 1) {
      return(paste0("Indicador: Monto total de ventas en ", df$Año, ": S/ ", comma(df$Monto), "."))
    }
    paste0("Indicador: Monto total de ventas. En el periodo seleccionado pasa de S/ ",
           comma(first(df$Monto)), " (", first(df$Año), ") a S/ ",
           comma(last(df$Monto)), " (", last(df$Año), ").")
  })
  
  # --- PREGUNTA 2: MAYOR CRECIMIENTO EN VENTAS ---
  
  output$plot_q2_crecimiento <- renderPlotly({
    req(nrow(datos_filtrados()) > 0)
    
    tiendas_sel <- unique(datos_filtrados()$Tienda)
    anios_sel <- sort(unique(datos_filtrados()$Año))
    anios_calculo <- sort(unique(c(min(anios_sel) - 1, anios_sel)))
    
    df_tiendas <- datos %>%
      filter(Tienda %in% tiendas_sel, Año %in% anios_calculo) %>%
      group_by(Tienda, Año) %>%
      summarise(Ventas = sum(Monto, na.rm = TRUE), .groups = "drop") %>%
      arrange(Tienda, Año) %>%
      group_by(Tienda) %>%
      mutate(
        Ventas_Prev = lag(Ventas),
        Var_Pct = ifelse(!is.na(Ventas_Prev) & Ventas_Prev > 0,
                         ((Ventas - Ventas_Prev) / Ventas_Prev) * 100,
                         NA_real_)
      ) %>%
      ungroup() %>%
      filter(Año %in% anios_sel, !is.na(Var_Pct))
    
    df_general <- datos %>%
      filter(Tienda %in% tiendas_sel, Año %in% anios_calculo) %>%
      group_by(Año) %>%
      summarise(Ventas = sum(Monto, na.rm = TRUE), .groups = "drop") %>%
      arrange(Año) %>%
      mutate(
        Ventas_Prev = lag(Ventas),
        Var_Pct = ifelse(!is.na(Ventas_Prev) & Ventas_Prev > 0,
                         ((Ventas - Ventas_Prev) / Ventas_Prev) * 100,
                         NA_real_)
      ) %>%
      filter(Año %in% anios_sel, !is.na(Var_Pct)) %>%
      mutate(Tienda = "General")
    
    df_plot <- bind_rows(df_tiendas, df_general) %>%
      mutate(
        Tienda = factor(Tienda, levels = c(sort(unique(df_tiendas$Tienda)), "General")),
        Año_f = factor(Año, levels = sort(unique(Año)))
      )
    
    validate(need(nrow(df_plot) > 0, "Seleccione al menos 2 años (o un rango con año previo) para evaluar el crecimiento interanual."))
    
    paleta_q2 <- c(colores_tienda, "General" = "#2C3E50")
    
    rango_y <- max(abs(df_plot$Var_Pct), na.rm = TRUE)
    offset_y <- max(rango_y * 0.08, 1.3)
    
    p <- ggplot(df_plot, aes(
      x = Año_f,
      y = Var_Pct,
      fill = Tienda,
      text = paste0(
        "Categoría: ", Tienda, "<br>",
        "Año: ", Año, " vs ", Año - 1, "<br>",
        "Variación Interanual: ", sprintf("%+.2f%%", Var_Pct), "<br>",
        "Ventas ", Año, ": S/ ", scales::comma(round(Ventas, 2)), "<br>",
        "Ventas ", Año - 1, ": S/ ", scales::comma(round(Ventas_Prev, 2))
      )
    )) +
      geom_col(
        position = position_dodge(width = 0.82),
        width = 0.72
      ) +
      geom_hline(yintercept = 0, color = "#666666", linewidth = 0.6) +
      geom_text(
        aes(
          y = ifelse(Var_Pct >= 0, Var_Pct + offset_y, Var_Pct - offset_y),
          label = sprintf("%+.1f%%", Var_Pct)
        ),
        position = position_dodge(width = 0.82),
        size = 2.8,
        show.legend = FALSE
      ) +
      scale_fill_manual(values = paleta_q2) +
      scale_y_continuous(
        labels = function(x) paste0(x, "%"),
        expand = expansion(mult = c(0.18, 0.18))
      ) +
      labs(
        x = "Año",
        y = "Variación % vs Año Anterior",
        fill = "Tienda"
      ) +
      theme_minimal()
    
    ggplotly(p, tooltip = "text") %>%
      layout(
        legend = list(orientation = "v", x = 1.02, y = 0.5),
        margin = list(r = 90, t = 15)
      )
  })
  
  output$txt_q2 <- renderText({
    df <- resumen_anual() %>% filter(!is.na(Var_Ventas_Pct))
    if (nrow(df) == 0) return("Seleccione al menos 2 años para evaluar el crecimiento interanual.")
    top <- df %>% slice_max(Var_Ventas_Pct, n = 1, with_ties = FALSE)
    signo <- ifelse(top$Var_Ventas_Pct >= 0, "+", "")
    paste0("Indicador: Variación porcentual anual. El mayor crecimiento se registró en ",
           top$Año, " con ", signo, round(top$Var_Ventas_Pct, 2), "%.")
  })
  
  # --- PREGUNTA 3: CANTIDAD DE OPERACIONES ---
  output$plot_q3_cantidad <- renderPlotly({
    df <- datos_filtrados() %>%
      group_by(Año, Tienda) %>%
      summarise(
        Cantidad_Anual = sum(Cantidad, na.rm = TRUE),
        .groups = "drop"
      )
    
    # Margen dinámico según el rango de valores visibles
    rango_y <- max(df$Cantidad_Anual, na.rm = TRUE) - min(df$Cantidad_Anual, na.rm = TRUE)
    umbral_cerca <- max(rango_y * 0.08, 1)
    desplazamiento <- max(rango_y * 0.05, 1)
    
    df <- df %>%
      group_by(Año) %>%
      arrange(desc(Cantidad_Anual), .by_group = TRUE) %>%
      mutate(
        diff_sup = lag(Cantidad_Anual, default = Inf) - Cantidad_Anual,
        pos_y = ifelse(diff_sup < umbral_cerca, Cantidad_Anual - desplazamiento, Cantidad_Anual + desplazamiento)
      ) %>%
      ungroup()
    
    p <- ggplot(df, aes(
      x = factor(Año),
      y = Cantidad_Anual,
      color = Tienda,
      group = Tienda,
      text = paste0(
        "Tienda: ", Tienda, "<br>",
        "Año: ", Año, "<br>",
        "Operaciones: ", scales::comma(Cantidad_Anual)
      )
    )) +
      geom_line(linewidth = 1.1) +
      geom_point(size = 3) +
      geom_text(
        aes(y = pos_y, label = scales::comma(Cantidad_Anual)),
        size = 3,
        show.legend = FALSE
      ) +
      scale_color_manual(values = colores_tienda) +
      scale_y_continuous(
        labels = scales::comma,
        expand = expansion(mult = c(0.12, 0.15))
      ) +
      labs(
        x = "Año",
        y = "Cantidad de Operaciones",
        color = "Tienda"
      ) +
      theme_minimal()
    
    ggplotly(p, tooltip = "text") %>%
      layout(
        legend = list(orientation = "h", x = 0.3, y = 1.12),
        margin = list(t = 40)
      )
  })
  
  output$txt_q3 <- renderText({
    df <- resumen_anual()
    paste0("Indicador: Cantidad de operaciones. Total acumulado: ", comma(sum(df$Cantidad)), " transacciones.")
  })
  
  # --- PREGUNTA 4: EVOLUCIÓN DEL TICKET PROMEDIO ---
  
  output$plot_q4_ticket_anual <- renderPlotly({
    req(nrow(datos_filtrados()) > 0)
    
    df <- datos_filtrados() %>%
      group_by(Año, Tienda) %>%
      summarise(
        Ticket_Promedio = sum(Monto, na.rm = TRUE) / sum(Cantidad, na.rm = TRUE),
        .groups = "drop"
      ) %>%
      filter(!is.na(Ticket_Promedio)) %>%
      group_by(Año) %>%
      arrange(desc(Ticket_Promedio), .by_group = TRUE) %>%
      mutate(
        diff_sup = lag(Ticket_Promedio, default = Inf) - Ticket_Promedio,
        pos_y = ifelse(diff_sup < 4, Ticket_Promedio - 2.3, Ticket_Promedio + 2.2)
      ) %>%
      ungroup()
    
    p <- ggplot(df, aes(
      x = factor(Año),
      y = Ticket_Promedio,
      color = Tienda,
      group = Tienda,
      text = paste0(
        "Tienda: ", Tienda, "<br>",
        "Año: ", Año, "<br>",
        "Ticket Promedio: S/ ", sprintf("%.2f", Ticket_Promedio)
      )
    )) +
      geom_line(linewidth = 1.1) +
      geom_point(size = 3) +
      geom_text(
        aes(y = pos_y, label = paste0("S/ ", sprintf("%.1f", Ticket_Promedio))),
        size = 3,
        show.legend = FALSE
      ) +
      scale_color_manual(values = colores_tienda) +
      scale_y_continuous(
        labels = scales::dollar_format(prefix = "S/ ", accuracy = 0.01),
        expand = expansion(mult = c(0.12, 0.15))
      ) +
      labs(
        x = "Año",
        y = "Ticket Promedio (S/)",
        color = "Tienda"
      ) +
      theme_minimal()
    
    ggplotly(p, tooltip = "text") %>%
      layout(
        legend = list(orientation = "h", x = 0.3, y = 1.12),
        margin = list(t = 40)
      )
  })
  
  output$txt_q4 <- renderText({
    df <- resumen_anual()
    if (nrow(df) == 1) {
      return(paste0("Indicador: Ticket promedio en ", df$Año, ": S/ ", round(df$Ticket_Prom, 2), "."))
    }
    paste0("Indicador: Ticket promedio (Monto / Cantidad). Varía de S/ ",
           round(first(df$Ticket_Prom), 2), " (", first(df$Año), ") a S/ ",
           round(last(df$Ticket_Prom), 2), " (", last(df$Año), ").")
  })
  
  # --- PREGUNTA 5: TICKET PROMEDIO MENSUAL EN TODOS LOS AÑOS SELECCIONADO (IDENTIFICACIÓN DE MÁXIMOS Y MÍNIMOS)
  
  output$plot_q5_ticket_mensual <- renderPlotly({
    req(nrow(datos_filtrados()) > 0)
    
    df <- datos_filtrados() %>%
      group_by(Mes, Tienda) %>%
      summarise(
        Ticket_Mensual = sum(Monto, na.rm = TRUE) / sum(Cantidad, na.rm = TRUE),
        .groups = "drop"
      ) %>%
      filter(!is.na(Ticket_Mensual))
    
    rango_y <- max(df$Ticket_Mensual, na.rm = TRUE) - min(df$Ticket_Mensual, na.rm = TRUE)
    umbral_cerca <- max(rango_y * 0.08, 1.5)
    desplazamiento <- max(rango_y * 0.05, 1.4)
    
    df <- df %>%
      group_by(Mes) %>%
      arrange(desc(Ticket_Mensual), .by_group = TRUE) %>%
      mutate(
        diff_sup = lag(Ticket_Mensual, default = Inf) - Ticket_Mensual,
        pos_y = ifelse(diff_sup < umbral_cerca, Ticket_Mensual - desplazamiento, Ticket_Mensual + desplazamiento)
      ) %>%
      ungroup()
    
    p <- ggplot(df, aes(
      x = Mes,
      y = Ticket_Mensual,
      color = Tienda,
      group = Tienda,
      text = paste0(
        "Tienda: ", Tienda, "<br>",
        "Mes: ", Mes, "<br>",
        "Ticket Promedio: S/ ", sprintf("%.2f", Ticket_Mensual)
      )
    )) +
      geom_line(linewidth = 1) +
      geom_point(size = 2.5) +
      geom_text(
        aes(y = pos_y, label = paste0("S/ ", sprintf("%.1f", Ticket_Mensual))),
        size = 2.5,
        show.legend = FALSE
      ) +
      scale_color_manual(values = colores_tienda) +
      scale_y_continuous(
        labels = scales::dollar_format(prefix = "S/ ", accuracy = 0.01),
        expand = expansion(mult = c(0.12, 0.16))
      ) +
      labs(
        x = "Mes",
        y = "Ticket Promedio Mensual (S/)",
        color = "Tienda"
      ) +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 35, hjust = 1))
    
    ggplotly(p, tooltip = "text") %>%
      layout(
        legend = list(orientation = "h", x = 0.3, y = 1.12),
        margin = list(t = 40, b = 55)
      )
  })
  
  output$txt_q5 <- renderText({
    df <- resumen_mensual()
    max_m <- df %>% slice_max(Ticket_Prom, n = 1, with_ties = FALSE)
    min_m <- df %>% slice_min(Ticket_Prom, n = 1, with_ties = FALSE)
    paste0("Indicador: Ticket mensual. Mayor ticket en ", max_m$Mes, " (S/ ", round(max_m$Ticket_Prom, 2),
           ") y menor ticket en ", min_m$Mes, " (S/ ", round(min_m$Ticket_Prom, 2), ").")
  })
  
  # --- PREGUNTA 6: EVOLUCIÓN DE UTILIDAD BRUTA ---
  
  output$plot_q6_utilidad <- renderPlotly({
    req(nrow(datos_filtrados()) > 0)
    
    col_utilidad <- if ("Utilidad_bruta" %in% names(datos_filtrados())) {
      "Utilidad_bruta"
    } else if ("Utilidad_Bruta" %in% names(datos_filtrados())) {
      "Utilidad_Bruta"
    } else if ("Utilidad" %in% names(datos_filtrados())) {
      "Utilidad"
    } else {
      names(datos_filtrados())[ncol(datos_filtrados())]
    }
    
    df_tiendas <- datos_filtrados() %>%
      mutate(.utilidad = suppressWarnings(as.numeric(.data[[col_utilidad]]))) %>%
      group_by(Año, Tienda) %>%
      summarise(
        Utilidad_Anual = sum(.utilidad, na.rm = TRUE),
        .groups = "drop"
      )
    
    df_general <- df_tiendas %>%
      group_by(Año) %>%
      summarise(
        Utilidad_Anual = sum(Utilidad_Anual, na.rm = TRUE),
        .groups = "drop"
      ) %>%
      mutate(Tienda = "General")
    
    tiendas_ord <- c(sort(unique(df_tiendas$Tienda)), "General")
    paleta_q6 <- c(colores_tienda, "General" = "#2C3E50")
    
    df <- bind_rows(df_tiendas, df_general) %>%
      mutate(
        Tienda = factor(Tienda, levels = tiendas_ord),
        Año_f = factor(Año, levels = sort(unique(Año)))
      )
    
    max_val <- max(df$Utilidad_Anual, na.rm = TRUE)
    min_val <- min(df$Utilidad_Anual, na.rm = TRUE)
    techo_y <- ceiling((max_val * 1.15) / 100) * 100
    piso_y <- if (min_val < 0) floor((min_val * 1.15) / 100) * 100 else 0
    cortes_y <- pretty(c(piso_y, techo_y), n = 4)
    if (length(cortes_y) > 5) {
      cortes_y <- round(seq(piso_y, techo_y, length.out = 5), -1)
    }
    
    offset_etiqueta <- max(abs(df$Utilidad_Anual), na.rm = TRUE) * 0.03
    
    p <- ggplot(df, aes(
      x = Año_f,
      y = Utilidad_Anual,
      fill = Tienda,
      text = paste0(
        "Categoría: ", Tienda, "<br>",
        "Año: ", Año, "<br>",
        "Utilidad Bruta: S/", scales::comma(round(Utilidad_Anual, 2)), "K"
      )
    )) +
      geom_col(
        position = position_dodge(width = 0.84),
        width = 0.72
      ) +
      geom_text(
        aes(
          y = ifelse(Utilidad_Anual >= 0, Utilidad_Anual + offset_etiqueta, Utilidad_Anual - offset_etiqueta),
          label = paste0("S/", scales::comma(round(Utilidad_Anual, 0)), "K")
        ),
        position = position_dodge(width = 0.84),
        vjust = ifelse(df$Utilidad_Anual >= 0, 0, 1),
        size = 2.3,
        show.legend = FALSE
      ) +
      scale_fill_manual(values = paleta_q6) +
      scale_y_continuous(
        breaks = cortes_y,
        labels = function(x) paste0("S/", scales::comma(x), "K"),
        expand = expansion(mult = c(0.08, 0.14))
      ) +
      labs(
        x = "Año",
        y = "Utilidad Bruta (Miles de S/)",
        fill = "Tienda"
      ) +
      theme_minimal()
    
    ggplotly(p, tooltip = "text") %>%
      layout(
        legend = list(orientation = "h", x = 0.25, y = 1.12),
        margin = list(b = 65, t = 20)
      )
  })
  
  output$txt_q6 <- renderText({
    df <- resumen_anual()
    paste0("Indicador: Utilidad bruta acumulada de S/ ", comma(sum(df$Utilidad), accuracy = 0.01), ".")
  })
  
  # --- PREGUNTA 7: PORCENTAJE DE MARGEN BRUTO ---
  
  output$plot_q7_margen <- renderPlotly({
    req(nrow(datos_filtrados()) > 0)
    
    df_base <- datos_filtrados()
    cols_actuales <- names(df_base)
    
    col_util <- if ("Utilidad_bruta" %in% cols_actuales) {
      "Utilidad_bruta"
    } else if ("Utilidada_bruta" %in% cols_actuales) {
      "Utilidada_bruta"
    } else if ("Utilidad_Bruta" %in% cols_actuales) {
      "Utilidad_Bruta"
    } else {
      matches <- grep("utilidad", cols_actuales, ignore.case = TRUE, value = TRUE)
      if (length(matches) > 0) matches[1] else NA_character_
    }
    
    validate(need(!is.na(col_util), "No se encontró la columna de utilidad en los datos."))
    
    df <- df_base %>%
      mutate(
        Año_num = suppressWarnings(as.integer(as.character(Año))),
        .util = suppressWarnings(as.numeric(.data[[col_util]])),
        .monto = suppressWarnings(as.numeric(Monto))
      ) %>%
      filter(!is.na(Año_num)) %>%
      group_by(Año = Año_num, Tienda) %>%
      summarise(
        Utilidad_Sum = sum(.util, na.rm = TRUE),
        Monto_Sum = sum(.monto, na.rm = TRUE),
        .groups = "drop"
      ) %>%
      mutate(
        Margen_Pct = ifelse(!is.na(Monto_Sum) & Monto_Sum != 0, (Utilidad_Sum / Monto_Sum) * 100, NA_real_)
      ) %>%
      filter(is.finite(Margen_Pct))
    
    validate(need(dplyr::n_distinct(df$Año) >= 2, "Seleccione al menos 2 años para visualizar la evolución del margen bruto."))
    
    anios_ord <- sort(unique(df$Año))
    rango_y <- max(df$Margen_Pct, na.rm = TRUE) - min(df$Margen_Pct, na.rm = TRUE)
    if (!is.finite(rango_y) || rango_y == 0) rango_y <- 5
    offset_y <- max(rango_y * 0.085, 0.25)
    
    df <- df %>%
      group_by(Año) %>%
      arrange(desc(Margen_Pct), .by_group = TRUE) %>%
      mutate(
        ord = dplyr::row_number(),
        n_tda = dplyr::n(),
        val_top = dplyr::first(Margen_Pct),
        val_bot = dplyr::last(Margen_Pct),
        gap_sup = val_top - Margen_Pct,
        gap_inf = Margen_Pct - val_bot,
        pos_y = dplyr::case_when(
          n_tda == 1 ~ Margen_Pct + offset_y,
          ord == 1 ~ Margen_Pct + offset_y,
          ord == n_tda ~ Margen_Pct - offset_y,
          gap_sup >= 2.2 * offset_y ~ Margen_Pct + offset_y,
          gap_inf >= 2.2 * offset_y ~ Margen_Pct - offset_y,
          TRUE ~ Margen_Pct
        ),
        pos_x = dplyr::case_when(
          ord > 1 & ord < n_tda & gap_sup < 2.2 * offset_y & gap_inf < 2.2 * offset_y ~ Año + 0.20,
          TRUE ~ as.numeric(Año)
        ),
        etq_margen = paste0(sprintf("%.1f", Margen_Pct), "%")
      ) %>%
      ungroup() %>%
      mutate(
        tooltip_txt = paste0(
          "Tienda: ", Tienda, "<br>",
          "Año: ", Año, "<br>",
          "Margen Bruto: ", sprintf("%.2f", Margen_Pct), "%<br>",
          "Utilidad Bruta: S/", scales::comma(round(Utilidad_Sum, 2)), "<br>",
          "Ventas: S/", scales::comma(round(Monto_Sum, 2))
        )
      )
    
    p <- ggplot(df, aes(
      x = Año,
      y = Margen_Pct,
      color = Tienda,
      group = Tienda,
      text = tooltip_txt
    )) +
      geom_line(linewidth = 1.2) +
      geom_point(size = 3.5) +
      geom_text(
        aes(x = pos_x, y = pos_y, label = etq_margen),
        size = 3,
        show.legend = FALSE
      ) +
      scale_color_manual(values = colores_tienda) +
      scale_x_continuous(
        breaks = anios_ord,
        expand = expansion(mult = c(0.08, 0.12))
      ) +
      scale_y_continuous(
        labels = function(x) paste0(round(x, 1), "%"),
        expand = expansion(mult = c(0.14, 0.16))
      ) +
      labs(
        x = "Año",
        y = "Margen Bruto (%)",
        color = "Tienda"
      ) +
      theme_minimal()
    
    ggplotly(p, tooltip = "text") %>%
      layout(
        legend = list(orientation = "h", x = 0.3, y = 1.12),
        margin = list(t = 45, b = 45)
      )
  })
  
  
  output$txt_q7 <- renderText({
    df <- datos_filtrados()
    m_global <- (sum(df$Utilidada_bruta, na.rm = TRUE) / sum(df$Monto, na.rm = TRUE)) * 100
    paste0("Indicador: Margen bruto (%). El margen bruto ponderado global es de ", round(m_global, 2), "%.")
  })
  
  # --- PREGUNTA 8: CORRELACIÓN TICKET PROMEDIO VS VENTAS ---
  output$plot_q8_correlacion <- renderPlotly({
    df <- datos_filtrados()
    validate(need(nrow(df) >= 3, "Se requieren al menos 3 observaciones para graficar la correlación."))
    p <- ggplot(df, aes(x = Ticket, y = Monto)) +
      geom_point(aes(color = Tienda,
                     text = paste0("Tienda: ", Tienda, " | ", Mes, " ", Año,
                                   "<br>Ticket: S/ ", round(Ticket, 2),
                                   "<br>Ventas: S/ ", comma(Monto))),
                 alpha = 0.75, size = 2.5) +
      geom_smooth(method = "lm", se = FALSE, color = "#2c3e50", linetype = "dashed") +
      scale_x_continuous(labels = label_dollar(prefix = "S/ ")) +
      scale_y_continuous(labels = label_number(prefix = "S/ ", scale_cut = cut_short_scale())) +
      labs(x = "Ticket Promedio (S/)", y = "Monto de Ventas (S/)") +
      theme_minimal()
    ggplotly(p, tooltip = "text")
  })
  
  output$txt_q8 <- renderText({
    df <- datos_filtrados()
    if (nrow(df) < 3) return("Se requieren al menos 3 observaciones para calcular la correlación.")
    r <- cor(df$Ticket, df$Monto, use = "complete.obs")
    tipo <- ifelse(abs(r) > 0.7, "fuerte", ifelse(abs(r) > 0.3, "moderada", "débil"))
    paste0("Indicador: Coeficiente de correlación de Pearson r = ", round(r, 3),
           " (relación ", tipo, " entre ticket promedio (S/) y monto de ventas(S/)).")
  })
  
  # --- PREGUNTA 9: MEJORES MESES (VENTAS Y UTILIDAD) ---
 
  output$plot_q9_mejores_meses <- renderPlotly({
    df <- resumen_mensual()
    req(nrow(df) > 0)
    
    df <- df %>%
      mutate(
        etq_monto = ifelse(
          Monto >= 1e6,
          paste0("S/", sprintf("%.1f", Monto / 1e6), "M"),
          paste0("S/", scales::comma(round(Monto / 1e3, 0)), "K")
        ),
        etq_util = ifelse(
          Utilidad >= 1e6,
          paste0("S/", sprintf("%.1f", Utilidad / 1e6), "M"),
          paste0("S/", scales::comma(round(Utilidad / 1e3, 0)), "K")
        )
      )
    
    plot_ly(df, x = ~Mes) %>%
      add_bars(
        y = ~Monto,
        name = "Ventas (S/)",
        marker = list(color = "#3498db"),
        text = ~etq_monto,
        textposition = "outside",
        textfont = list(size = 10, color = "#2c3e50"),
        hovertemplate = "Mes: %{x}<br>Ventas: S/%{y:,.2f}<extra></extra>"
      ) %>%
      add_bars(
        y = ~Utilidad,
        name = "Utilidad Bruta",
        marker = list(color = "#2ecc71"),
        text = ~etq_util,
        textposition = "outside",
        textfont = list(size = 10, color = "#1e8449"),
        hovertemplate = "Mes: %{x}<br>Utilidad: S/%{y:,.2f}<extra></extra>"
      ) %>%
      layout(
        barmode = "group",
        xaxis = list(title = "Mes"),
        yaxis = list(title = "Monto (S/)", tickprefix = "S/"),
        legend = list(orientation = "h", x = 0.35, y = 1.1),
        margin = list(t = 50)
      )
  })
  
  output$txt_q9 <- renderText({
    df <- resumen_mensual()
    top_v <- df %>% slice_max(Monto, n = 1, with_ties = FALSE)
    top_u <- df %>% slice_max(Utilidad, n = 1, with_ties = FALSE)
    paste0("Indicador: Ventas y Utilidad mensual. Mayor venta en ", top_v$Mes,
           " (S/ ", comma(top_v$Monto), ") y mayor utilidad en ", top_u$Mes,
           " (S/ ", comma(top_u$Utilidad), ").")
  })
  
  # --- COMPARATIVO MENSUAL DE VENTAS POR TIENDA ---
  output$plot_q9_ventas_mes_tienda <- renderPlotly({
    req(nrow(datos_filtrados()) > 0)
    
    orden_meses <- c(
      "ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO",
      "JULIO", "AGOSTO", "SETIEMBRE", "OCTUBRE", "NOVIEMBRE", "DICIEMBRE"
    )
    
    df <- datos_filtrados() %>%
      mutate(
        Mes_clean = toupper(trimws(as.character(Mes))),
        Mes_f = factor(Mes_clean, levels = orden_meses),
        Tienda = as.character(Tienda),
        .monto = suppressWarnings(as.numeric(Monto))
      ) %>%
      filter(!is.na(Mes_f)) %>%
      group_by(Mes_f, Tienda) %>%
      summarise(
        Ventas = sum(.monto, na.rm = TRUE),
        .groups = "drop"
      ) %>%
      mutate(
        etq_ventas = ifelse(
          Ventas >= 1e6,
          paste0("S/", sprintf("%.1f", Ventas / 1e6), "M"),
          paste0("S/", scales::comma(round(Ventas / 1e3, 0)), "K")
        )
      ) %>%
      arrange(Mes_f, Tienda)
    
    validate(need(nrow(df) > 0, "No hay datos de ventas mensuales para mostrar."))
    
    paleta_q9 <- if (exists("colores_tienda") && !is.null(colores_tienda)) {
      colores_tienda
    } else {
      c("P1" = "#f8766d", "P2" = "#00ba38", "P3" = "#619cff")
    }
    
    plot_ly(
      data = df,
      x = ~Mes_f,
      y = ~Ventas,
      color = ~Tienda,
      colors = paleta_q9,
      type = "bar",
      text = ~etq_ventas,
      textposition = "outside",
      textfont = list(size = 9),
      hovertemplate = paste0(
        "<b>%{fullData.name}</b><br>",
        "Mes: %{x}<br>",
        "Ventas: S/%{y:,.2f}<extra></extra>"
      )
    ) %>%
      layout(
        barmode = "group",
        xaxis = list(
          title = "Mes",
          categoryorder = "array",
          categoryarray = orden_meses
        ),
        yaxis = list(
          title = "Ventas (S/)",
          tickprefix = "S/"
        ),
        legend = list(orientation = "h", x = 0.35, y = 1.12),
        margin = list(t = 55, b = 50)
      )
  })
  
  
  
  # --- PREGUNTA 10: VENTAS VS MARGEN BRUTO (%) ---

  output$plot_q10_ventas_margen <- renderPlotly({
    df <- resumen_anual()
    req(nrow(df) > 0)
    
    max_margen <- max(df$Margen_Pct, na.rm = TRUE)
    if (!is.finite(max_margen) || max_margen <= 0) max_margen <- 50
    
    df <- df %>%
      mutate(
        etq_ventas = paste0("S/", sprintf("%.1f", Monto / 1e6), "M"),
        etq_margen = paste0(sprintf("%.1f", Margen_Pct), "%")
      )
    
    plot_ly(df, x = ~factor(Año)) %>%
      add_bars(
        y = ~Monto,
        name = "Ventas (M S/)",
        marker = list(color = "#bdc3c7"),
        text = ~etq_ventas,
        textposition = "inside",
        insidetextanchor = "middle",
        textfont = list(color = "#2c3e50", size = 11),
        hovertemplate = "Año: %{x}<br>Ventas: S/%{y:,.2f}<extra></extra>"
      ) %>%
      add_trace(
        y = ~Margen_Pct,
        name = "Margen Bruto (%)",
        yaxis = "y2",
        type = "scatter",
        mode = "lines+markers+text",
        text = ~etq_margen,
        textposition = "top center",
        textfont = list(color = "#c0392b", size = 11),
        line = list(color = "#e74c3c", width = 3),
        marker = list(color = "#e74c3c", size = 8),
        hovertemplate = "Año: %{x}<br>Margen: %{y:.2f}%<extra></extra>"
      ) %>%
      layout(
        xaxis = list(title = "Año"),
        yaxis = list(
          title = "Ventas (M S/)",
          side = "left",
          nticks = 5,
          tickprefix = "S/"
        ),
        yaxis2 = list(
          title = list(text = "Margen Bruto (%)", standoff = 12),
          overlaying = "y",
          side = "right",
          nticks = 5,
          ticksuffix = "%",
          range = c(0, max_margen * 1.3),
          showgrid = FALSE
        ),
        legend = list(orientation = "h", x = 0.25, y = 1.15),
        margin = list(l = 70, r = 80, t = 45, b = 50)
      )
  })
  
  
  output$txt_q10 <- renderText({
    "Indicador: Comparativa Ventas (M S/) vs. Margen (%). Permite evaluar si la expansión de ingresos mantiene o diluye el margen porcentual."
  })
  
  # --- PESTAÑA 5: TABLA RESUMEN Y MODELO LINEAL (MCO) ---
  output$tabla_resumen <- renderTable({
    datos_filtrados() %>%
      group_by(Tienda, Año) %>%
      summarise(
        Meses = n(),
        `Ventas (S/)` = sum(Monto, na.rm = TRUE),
        Operaciones = sum(Cantidad, na.rm = TRUE),
        `Utilidad Bruta (S/)` = sum(Utilidada_bruta, na.rm = TRUE),
        `Ticket Prom. (S/)` = sum(Monto, na.rm = TRUE) / sum(Cantidad, na.rm = TRUE),
        `Margen Bruto (%)` = (sum(Utilidada_bruta, na.rm = TRUE) / sum(Monto, na.rm = TRUE)) * 100,
        .groups = "drop"
      ) %>%
      arrange(Tienda, Año)
  }, digits = 2, striped = TRUE, hover = TRUE, bordered = TRUE)
  
  output$ajuste_modelo <- renderPrint({
    summary(modelo_lm())
  })
  
  output$txt_modelo <- renderText({
    mod <- modelo_lm()
    s <- summary(mod)
    b1 <- coef(mod)[["Ticket"]]
    r2 <- round(s$r.squared*100,2)
    n_obs <- nobs(mod)
    paste0(
      "Modelo descriptivo por MCO (n = ", n_obs, " observaciones mensuales): ",
      
      "en promedio, cuando el ticket sube S/ 1, ",
      "las ventas mensuales aumentan en S/ ", comma(b1, accuracy = 0.01), ". ",
      "El ticket promedio explica el ", r2, "% de la variación de las ventas; el ",
      round(100 - r2, 2), "% restante responde a otros factores."
    )
  })
}

# ==============================================================================
# 4. EJECUCIÓN DE LA APLICACIÓN
# ==============================================================================
shinyApp(ui = ui, server = server)