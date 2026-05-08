library(shiny)
library(pdftools)
library(qpdf)
library(bslib)


inicio <- function() {
  nav_panel(
    title = "Inicio", value = "Inicio",
    div(
      class = "container contenedor-principal",
      style = "padding: 60px 20px; align-items: center; text-align: center; border: none; box-shadow: none; background: transparent;",
      h1("LibrePDF", style = "color: var(--primario); font-size: 4rem; font-weight: 800; margin-bottom: 20px;"),
      p("Tu suite gratuita y profesional para manejo de PDFs.", style = "font-size: 1.4rem; color: var(--texto); opacity: 0.9; margin-bottom: 40px;"),
      h3("¿Qué deseas hacer?", style = "margin-bottom: 30px; font-weight: bold;"),
      div(
        style = "display: flex; gap: 30px; justify-content: center; flex-wrap: wrap; color:var(--texto)",
        actionButton("ir_dividir", HTML("<span style='font-size: 45px; display: block; margin-bottom: 15px;'>✂️</span>Dividir PDFs"), class = "btn-seleccionar"),
        actionButton("ir_unir", HTML("<span style='font-size: 45px; display: block; margin-bottom: 15px;'>🔗</span>Unir PDFs"), class = "btn-seleccionar"),
        actionButton("ir_rotar", HTML("<span style='font-size: 45px; display: block; margin-bottom: 15px;'>&#x21BB;</span>Rotar PDFs"), class = "btn-seleccionar")
      )
    )
  )
}

dividirPdfs <- function() {
  nav_panel(
    title = "Dividir",
    div(
      class = "container contenedor-principal",
      h2("Herramienta para dividir PDFs"),
      div(
        class = "contenedor-secundario",
        div(
          class = "contenedor-elementos",
          h3("Cargar archivo"),
          fileInput(
            inputId = "pdfPorDividir",
            label = NULL,
            accept = ".pdf",
            buttonLabel = "Buscar..",
            placeholder = "Sin archivo"
          )
        ),
        div(
          class = "contenedor-elementos",
          h3("Indique el número de paginas"),
          numericInput(
            inputId = "numeroPaginas",
            label = NULL,
            value = 1,
            min = 1,
            step = 1
          )
        ),
        div(
          class = "contenedor-elementos",
          h3("¿Todo listo?"),
          actionButton(inputId = "botonDividir", label = "Procesar", class = "button-64")
        )
      ),
      uiOutput("vistaPrevia", class = "contenedor-pdfs")
    )
  )
}

unirPdfs <- function() {
  nav_panel(
    title = "Unir",
    div(
      class = "container contenedor-principal",
      h2("Herramienta para unir PDFs"),
      div(
        class = "contenedor-secundario", style = "justify-content: center;",
        div(
          class = "contenedor-elementos",
          h3("Cargar archivos"),
          fileInput(
            inputId = "pdfsPorUnir",
            label = NULL,
            multiple = TRUE,
            accept = ".pdf",
            buttonLabel = "Buscar..",
            placeholder = "Selecciona múltiples archivos"
          )
        ),
        div(
          class = "contenedor-elementos",
          h3("¿Todo listo?"),
          actionButton(inputId = "botonUnir", label = "Procesar", class = "button-64")
        )
      ),
      uiOutput("resultadoUnirPdf", style = "display: flex; justify-content: center; width: 100%; margin-bottom: 30px;")
    )
  )
}

rotarPdfs <- function() {
  nav_panel(
    title = "Rotar",
    div(
      class = "container contenedor-principal",
      h2("Herramienta para rotar PDFs por lote"),
      div(
        class = "contenedor-secundario", style = "justify-content: center;",
        div(
          class = "contenedor-elementos",
          h3("Cargar múltiples archivos"),
          fileInput(
            inputId = "pdfsPorRotar",
            label = NULL,
            multiple = TRUE,
            accept = ".pdf",
            buttonLabel = "Buscar..",
            placeholder = "Selecciona múltiples archivos"
          )
        ),
        div(
          class = "contenedor-elementos",
          h3("¿Todo listo?"),
          actionButton(inputId = "botonRotarMasivo", label = "Procesar", class = "button-64")
        )
      ),
      uiOutput("vistaPreviaRotarMasivo", class = "contenedor-pdfs")
    )
  )
}


ui <- navbarPage(
  id = "main_nav",
  theme = bs_theme(
    bg = "#0a1416",
    fg = "#f8fafc",
    primary = "#00e0f0",
    success = "#00e0f0",
    info = "#00e0f0",
    base_font = font_google("Inter"),
    heading_font = font_google("Inter")
  ),
  tags$head(
    tags$link(href = "styles.css", rel = "stylesheet")
  ),
  title = div(tags$img(src = "logoSinTexto.jpg", height = "25px"), "LibrePDF"),
  inicio(),
  dividirPdfs(),
  unirPdfs(),
  rotarPdfs()
)

# Define server logic required to draw a histogram
server <- function(input, output, session) {
  observeEvent(input$ir_dividir, {
    updateNavbarPage(session, "main_nav", selected = "Dividir")
  })
  observeEvent(input$ir_unir, {
    updateNavbarPage(session, "main_nav", selected = "Unir")
  })
  observeEvent(input$ir_rotar, {
    updateNavbarPage(session, "main_nav", selected = "Rotar")
  })

  # Crear la carpeta para guardar los archivos
  carpeta <- file.path(tempdir())
  pathPNGs <- file.path(carpeta, "pngs")
  pathPDFs <- file.path(carpeta, "pdfs")
  if (!dir.exists(pathPNGs)) {
    dir.create(pathPNGs)
  }

  if (!dir.exists(pathPDFs)) {
    dir.create(pathPDFs)
  }

  pathPDFUnido <- file.path(carpeta, "pdf_unido")
  if (!dir.exists(pathPDFUnido)) {
    dir.create(pathPDFUnido)
  }

  pathRotarPNGs <- file.path(carpeta, "rotar_pngs")
  pathRotarPDFs <- file.path(carpeta, "rotar_pdfs")
  if (!dir.exists(pathRotarPNGs)) dir.create(pathRotarPNGs)
  if (!dir.exists(pathRotarPDFs)) dir.create(pathRotarPDFs)

  shiny::addResourcePath("previsualizaciones", pathPNGs)
  shiny::addResourcePath("pdfDivididos", pathPDFs)
  shiny::addResourcePath("pdfUnido_web", pathPDFUnido)
  shiny::addResourcePath("rotar_prev", pathRotarPNGs)
  # Al cargar el archivo pdf

  output$vistaPrevia <- renderUI({
    req(input$pdfPorDividir)
    req(input$numeroPaginas)

    if (input$numeroPaginas < 1) {
      return(div("Ingrese un valor valido."))
    }
    # Limpiar directorio de vistas previas anteriores
    file.remove(list.files(pathPNGs, full.names = TRUE))
    file.remove(list.files(pathPDFs, full.names = TRUE))
    # --- Información del archivo ---
    informacionArchivo <- pdf_info(input$pdfPorDividir$datapath)
    totalPaginas <- informacionArchivo$pages
    dividirCada <- input$numeroPaginas
    cantidadPdfs <- ceiling(totalPaginas / dividirCada)

    elementosUI <- lapply(1:cantidadPdfs, function(i) {
      # --- Lógica de páginas ---
      inicio <- ((i - 1) * dividirCada) + 1
      fin <- min(i * dividirCada, totalPaginas)

      # 1. Ruta del DISCO (para guardar el archivo con pdf_convert)
      nombreArchivoInicio <- file.path(pathPNGs, paste0(inicio, ".png"))

      # 2. Ruta WEB (para mostrar en el navegador con img(src=...))
      #    Debe coincidir con el alias de addResourcePath()
      rutaWebInicio <- file.path("previsualizaciones", paste0(inicio, ".png"))

      # --- Creando PNG de la página de INICIO ---
      suppressWarnings(pdf_convert(
        input$pdfPorDividir$datapath,
        format = "png",
        pages = inicio,
        filenames = nombreArchivoInicio,
        # Usar ruta de DISCO
        dpi = 72
      ))

      # Inicializar las variables de la página 'fin' como NULL
      rutaWebFin <- NULL

      if (inicio != fin) {
        # 1. Ruta del DISCO
        nombreArchivoFin <- file.path(pathPNGs, paste0(fin, ".png"))

        # 2. Ruta WEB
        rutaWebFin <- file.path("previsualizaciones", paste0(fin, ".png"))

        # --- Creando PNG de la página de FIN ---
        suppressWarnings(pdf_convert(
          input$pdfPorDividir$datapath,
          format = "png",
          pages = fin,
          filenames = nombreArchivoFin,
          # Usar ruta de DISCO
          dpi = 72
        ))
      }

      # --- Devolver el elemento UI para ESTA iteración ---
      div(
        class = "contenedor-pdfs-vista-previa",
        p(if (inicio != fin) {
          paste(inicio, fin, sep = " - ")
        } else {
          inicio
        }),
        # Usar las rutas WEB para el atributo 'src'
        div(
          class = "vista-previa", style = "position: relative;",
          tags$button(
            HTML("&#x21BB;"), # Unicode for clockwise arrow
            title = "Rotar página",
            style = "position: absolute; top: 15px; right: 15px; z-index: 10; background: var(--primario); color: var(--fondo-principal); border: none; border-radius: 50%; width: 40px; height: 40px; font-size: 24px; font-weight: bold; cursor: pointer; box-shadow: 0 4px 10px rgba(0, 224, 240, 0.5); display: flex; align-items: center; justify-content: center; transition: all 0.2s ease;",
            onclick = paste0("var deg = parseInt($(this).attr('data-deg')) + 90; if(deg >= 360) { deg = 0; } $(this).attr('data-deg', deg); $('#img_inicio_", i, "').css('transform', 'rotate(' + deg + 'deg)'); $('#img_fin_", i, "').css('transform', 'rotate(' + deg + 'deg)'); Shiny.setInputValue('rotacion_chunk_", i, "', deg);"),
            `data-deg` = 0,
            onmouseover = "$(this).css('transform', 'scale(1.1)');",
            onmouseout = "$(this).css('transform', 'scale(1)');"
          ),
          div(img(src = rutaWebInicio, id = paste0("img_inicio_", i), style = "transition: transform 0.3s ease;")),
          div(if (inicio != fin) img(src = rutaWebFin, id = paste0("img_fin_", i), style = "transition: transform 0.3s ease;"))
        )
      )
    }) # Fin de lapply

    # --- Devolver la LISTA COMPLETA de elementos UI ---
    # tagList es el contenedor estándar para una lista de elementos UI
    return(tagList(elementosUI))
  })

  pathsPDFs <- reactiveValues(paths = list())

  observeEvent(input$botonDividir, {
    req(input$botonDividir)

    if (input$numeroPaginas < 1) {
      showModal(
        modalDialog(
          title = "Valor invalido",
          easyClose = T,
          "Por favor ingrese un valor valido.",
          footer = modalButton("Cerrar")
        )
      )

      return()
    }

    if (is.null(input$pdfPorDividir)) {
      showModal(
        modalDialog(
          title = "Sin archivo por dividir.",
          easyClose = T,
          "Por favor ingrese un archivo para dividir.",
          footer = modalButton("Cerrar")
        )
      )
      return()
    }

    informacionArchivo <- pdf_info(input$pdfPorDividir$datapath)
    totalPaginas <- informacionArchivo$pages
    dividirCada <- input$numeroPaginas
    cantidadPdfs <- ceiling(totalPaginas / dividirCada)

    # --- Creando PDF ---
    pathsPDFs$path <- character(0)

    if (dividirCada == 1) {
      archivos_generados <- pdf_split(input$pdfPorDividir$datapath, output = file.path(pathPDFs, "FreePDF"))

      for (i in seq_along(archivos_generados)) {
        chunk_pdf <- archivos_generados[i]
        rotacion_i <- as.integer(input[[paste0("rotacion_chunk_", i)]])
        if (length(rotacion_i) > 0 && !is.na(rotacion_i) && rotacion_i > 0) {
          temp_rot <- file.path(pathPDFs, paste0("FreePDF_", i, "_rot.pdf"))
          qpdf::pdf_rotate_pages(chunk_pdf, pages = 1, angle = rotacion_i, output = temp_rot)
          file.rename(temp_rot, chunk_pdf)
        }
        pathsPDFs$path <- c(pathsPDFs$path, chunk_pdf)
      }
    } else {
      for (i in 1:cantidadPdfs) {
        # --- Lógica de páginas ---
        inicio <- ((i - 1) * dividirCada) + 1
        fin <- min(i * dividirCada, totalPaginas)

        chunk_pdf <- file.path(pathPDFs, paste0("FreePDF_", i, ".pdf"))
        pdf_subset(input$pdfPorDividir$datapath, pages = inicio:fin, output = chunk_pdf)

        rotacion_i <- as.integer(input[[paste0("rotacion_chunk_", i)]])
        if (length(rotacion_i) > 0 && !is.na(rotacion_i) && rotacion_i > 0) {
          temp_rot <- file.path(pathPDFs, paste0("FreePDF_", i, "_rot.pdf"))
          num_pages <- fin - inicio + 1
          qpdf::pdf_rotate_pages(chunk_pdf, pages = 1:num_pages, angle = rotacion_i, output = temp_rot)
          file.rename(temp_rot, chunk_pdf)
        }

        pathsPDFs$path <- c(pathsPDFs$path, chunk_pdf)
      }
    }

    showModal(
      modalDialog(
        title = "Tus archivos estan listos.",
        easyClose = T,
        downloadButton("descargarPdfsDividos", "Descargar"),
        footer = modalButton("Cerrar")
      )
    )
  })

  output$descargarPdfsDividos <- downloadHandler(
    filename = paste0("FreePDF_", format(Sys.time(), "%H-%M"), ".zip"),
    content = function(file) {
      rutas <- pathsPDFs$path

      wdOriginal <- getwd()

      on.exit(setwd(wdOriginal))

      dirRaiz <- dirname(rutas[1])

      archivos <- basename(rutas)

      setwd(dirRaiz)

      zip::zip(file, files = archivos)
    },
    contentType = "application/zip"
  )

  pathPDFUnidoReactivo <- reactiveValues(path = NULL, rutaWeb = NULL)

  observeEvent(input$pdfsPorUnir, {
    req(input$pdfsPorUnir)

    # Generar un nombre único para evitar problemas de caché en el iframe
    nombreArchivo <- paste0("FreePDF_Unidas_", as.integer(Sys.time()), ".pdf")
    outputPath <- file.path(pathPDFUnido, nombreArchivo)

    # Combinar automáticamente para previsualizar
    if (nrow(input$pdfsPorUnir) > 1) {
      qpdf::pdf_combine(input$pdfsPorUnir$datapath, output = outputPath)
    } else {
      file.copy(input$pdfsPorUnir$datapath[1], outputPath)
    }

    pathPDFUnidoReactivo$path <- outputPath
    pathPDFUnidoReactivo$rutaWeb <- file.path("pdfUnido_web", nombreArchivo)
  })

  observeEvent(input$botonUnir, {
    req(input$botonUnir)

    if (is.null(input$pdfsPorUnir) || nrow(input$pdfsPorUnir) < 2) {
      showModal(
        modalDialog(
          title = "Archivos insuficientes",
          easyClose = T,
          "Por favor suba al menos dos archivos PDF para poder unirlos.",
          footer = modalButton("Cerrar")
        )
      )
      return()
    }

    # El archivo ya se pre-procesó y está en pathPDFUnidoReactivo$path
    if (!is.null(pathPDFUnidoReactivo$path) && file.exists(pathPDFUnidoReactivo$path)) {
      showModal(
        modalDialog(
          title = "Tu archivo está listo.",
          easyClose = T,
          downloadButton("descargarPdfUnido", "Descargar"),
          footer = modalButton("Cerrar")
        )
      )
    }
  })

  output$resultadoUnirPdf <- renderUI({
    req(pathPDFUnidoReactivo$rutaWeb)

    div(
      class = "contenedor-pdfs-vista-previa", style = "width: 80%; height: 75vh;",
      p("Resultado de la Unión:"),
      tags$iframe(src = pathPDFUnidoReactivo$rutaWeb, width = "100%", height = "100%", style = "border: none; background: #fff;")
    )
  })

  output$descargarPdfUnido <- downloadHandler(
    filename = function() {
      paste0("FreePDF_Unido_", format(Sys.time(), "%H-%M"), ".pdf")
    },
    content = function(file) {
      file.copy(pathPDFUnidoReactivo$path, file)
    },
    contentType = "application/pdf"
  )

  output$vistaPreviaRotarMasivo <- renderUI({
    req(input$pdfsPorRotar)

    file.remove(list.files(pathRotarPNGs, full.names = TRUE))
    file.remove(list.files(pathRotarPDFs, full.names = TRUE))

    cantidadPdfs <- nrow(input$pdfsPorRotar)

    elementosUI <- lapply(1:cantidadPdfs, function(i) {
      nombreArchivoInicio <- file.path(pathRotarPNGs, paste0(i, ".png"))
      rutaWebInicio <- file.path("rotar_prev", paste0(i, ".png"))

      suppressWarnings(pdf_convert(
        input$pdfsPorRotar$datapath[i],
        format = "png",
        pages = 1,
        filenames = nombreArchivoInicio,
        dpi = 72
      ))

      nombreCorto <- input$pdfsPorRotar$name[i]
      if (nchar(nombreCorto) > 25) {
        nombreCorto <- paste0(substr(nombreCorto, 1, 22), "...")
      }

      div(
        class = "contenedor-pdfs-vista-previa",
        p(nombreCorto),
        div(
          class = "vista-previa", style = "position: relative;",
          tags$button(
            HTML("&#x21BB;"),
            title = "Rotar PDF completo",
            style = "position: absolute; top: 15px; right: 15px; z-index: 10; background: var(--primario); color: var(--fondo-principal); border: none; border-radius: 50%; width: 40px; height: 40px; font-size: 24px; font-weight: bold; cursor: pointer; box-shadow: 0 4px 10px rgba(0, 224, 240, 0.5); display: flex; align-items: center; justify-content: center; transition: all 0.2s ease;",
            onclick = paste0("var deg = parseInt($(this).attr('data-deg')) + 90; if(deg >= 360) { deg = 0; } $(this).attr('data-deg', deg); $('#img_rotar_", i, "').css('transform', 'rotate(' + deg + 'deg)'); Shiny.setInputValue('rotacion_masiva_", i, "', deg);"),
            `data-deg` = 0,
            onmouseover = "$(this).css('transform', 'scale(1.1)');",
            onmouseout = "$(this).css('transform', 'scale(1)');"
          ),
          div(img(src = rutaWebInicio, id = paste0("img_rotar_", i), style = "transition: transform 0.3s ease;"))
        )
      )
    })

    return(tagList(elementosUI))
  })

  pathsRotarZipped <- reactiveValues(paths = list())

  observeEvent(input$botonRotarMasivo, {
    req(input$botonRotarMasivo)

    if (is.null(input$pdfsPorRotar) || nrow(input$pdfsPorRotar) < 1) {
      showModal(
        modalDialog(
          title = "Archivos insuficientes",
          easyClose = T,
          "Por favor suba al menos un archivo PDF.",
          footer = modalButton("Cerrar")
        )
      )
      return()
    }

    cantidadPdfs <- nrow(input$pdfsPorRotar)
    pathsRotarZipped$paths <- character(0)

    for (i in 1:cantidadPdfs) {
      rotacion_i <- as.integer(input[[paste0("rotacion_masiva_", i)]])
      if (length(rotacion_i) == 0 || is.na(rotacion_i)) {
        rotacion_i <- 0
      }

      output_pdf <- file.path(pathRotarPDFs, paste0("Rotado_", input$pdfsPorRotar$name[i]))

      if (rotacion_i > 0) {
        info <- pdf_info(input$pdfsPorRotar$datapath[i])
        qpdf::pdf_rotate_pages(input$pdfsPorRotar$datapath[i], pages = 1:info$pages, angle = rotacion_i, output = output_pdf)
      } else {
        file.copy(input$pdfsPorRotar$datapath[i], output_pdf)
      }

      pathsRotarZipped$paths <- c(pathsRotarZipped$paths, output_pdf)
    }

    showModal(
      modalDialog(
        title = "Tus archivos están rotados y listos.",
        easyClose = T,
        downloadButton("descargarPdfsRotados", "Descargar ZIP"),
        footer = modalButton("Cerrar")
      )
    )
  })

  output$descargarPdfsRotados <- downloadHandler(
    filename = paste0("FreePDF_Rotados_", format(Sys.time(), "%H-%M"), ".zip"),
    content = function(file) {
      rutas <- pathsRotarZipped$paths
      wdOriginal <- getwd()
      on.exit(setwd(wdOriginal))
      dirRaiz <- dirname(rutas[1])
      archivos <- basename(rutas)
      setwd(dirRaiz)
      zip::zip(file, files = archivos)
    },
    contentType = "application/zip"
  )
}

options(shiny.autoreload = TRUE)
# Run the application
shinyApp(ui = ui, server = server)
