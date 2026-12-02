library(shiny)
library(bslib)
library(ggplot2)
library(dplyr)
library(DT)

##############

# Seção de carregar os códigos e os dados, usando a função carregar_dados() desenvolvida na analise.R

##############

scripts <- c(
  "codigos/analise.R",
  "codigos/visualizacao.R"
)

# Verificar existência dos arquivos
for (script in scripts) {
  
  if (!file.exists(script)) {
    stop(paste("Arquivo não encontrado:", script))
  }
  
  source(script)
}

# Carregar dados do IELTS
dados <- carregar_dados_ielts()

# Parte de adicionar cada uma
demo_by_first_language <- dados$demo_by_first_language
demo_by_nationality <- dados$demo_by_nationality
demo_by_reasons <- dados$demo_by_reasons
performance_by_first_language <- dados$performance_by_first_language
performance_by_nationality <- dados$performance_by_nationality


##############

# breve introdução ao tema

##############

#feita essa variável para consultar na hora de editar o tema (serve junto com o Css)

tema <- bs_theme(       #Aqui, basta consultar o site do bootswatch e pegar o que preferir
  version = 5,
  bootswatch = "flatly",
  bg = "#FFFFFF",
  fg = "#263238",
  primary = "#2B7BBB"
)

##############

# Organização das páginas

##############

paginas <- c(
  "pagina_1"  = "Nacionalidade",
  "pagina_2"  = "Linguagem",
  "pagina_3"  = "Motivações",
  "pagina_4"  = "Continente",
  "pagina_5"  = "Tipo de teste",
  "pagina_6"  = "Notas",
  "pagina_7"  = "Comparação",
  "pagina_8"  = "Tendência",
  "pagina_9"  = "Ranking",
  "pagina_10" = "Tabelas"
)

#descricoes das paginas

descricoes <- c(
  "pagina_1"  = "Média das partes e distribuição das notas de acordo com a nacionalidade.",
  "pagina_2"  = "Média e distribuição das notas de acordo com a primeira língua.",
  "pagina_3"  = "Distribuição das notas por motivo de realização do teste.",
  "pagina_4"  = "Distribuição das notas médias das partes do teste entre os continentes.",
  "pagina_5"  = "Comparação das distribuições acumuladas por percentual entre Academic e General Training.",
  "pagina_6"  = "Comparação das notas médias entre as partes e os tipos de teste.",
  "pagina_7"  = "Comparação das notas médias entre as partes por continente.",
  "pagina_8"  = "Comparação da distribuição percentual das bandas entre os anos",
  "pagina_9"  = "Ranking dos melhores overall",
  "pagina_10" = "Tabelas dos resultados dos exames(as linhas não equivalem a observações por indivíduo)"
)


##############

# Interface do app

##############

ui <- page_sidebar(
  
  theme = tema,
  
  # Título superior
  title = div(
    tags$strong("IELTS Statistics Observatory"),
    
    tags$small(
      "STATISTICAL REPORT",
      style = "
        display: block;
        font-size: 0.65rem;
        letter-spacing: 2px;
        opacity: 0.7;
      "
    )
  ),
  
  tags$head(
    tags$link(
      rel = "stylesheet",
      type = "text/css",
      href = "style.css"
    )
  ),
  
  ##############
  
  # barra lateral (de consulta e filtros)
  
  ##############
  
  sidebar = sidebar(
    
    width = "270px",
    open = "desktop",
    
    # PÁGINAS
    h5("PÁGINAS"),
    
    selectInput(
      inputId = "pagina_atual",
      label = NULL,
      
      choices = setNames(
        names(paginas),
        unname(paginas)
      ),
      
      selected = "pagina_1",
      width = "100%"
    ),
    
    hr(),
    
    # FILTROS
    h5("FILTROS"),
    
    uiOutput("filtros_pagina"),
    hr(),
    
    
  ),
  
  
  
  ##############
  
  # Area principal
  
  ##############
  
  uiOutput("conteudo_pagina")
  
)


##############

# servidor

##############

server <- function(input, output, session) {
  
  
  # Conteúdo das paginas
  output$filtros_pagina <- renderUI({
    
    req(input$pagina_atual)
    
    switch(
      input$pagina_atual,
      
      # PÁGINA 1 - NACIONALIDADE
      "pagina_1" = tagList(
        selectInput(
          "nationality",
          "Nacionalidade",
          choices = vetor_nationality(performance_by_nationality)
        ),
        
        selectInput(
          "year",
          "Ano de realização",
          choices = vetor_year(performance_by_nationality)
        ),
        
        selectInput(
          "type",
          "Tipo do teste",
          choices = vetor_type(performance_by_nationality)
        )
      ),
      
      # PÁGINA 2 - LINGUAGEM
      "pagina_2" = tagList(
        
        selectInput(
          "language",
          "Primeira língua",
          choices = vetor_language(performance_by_first_language)
        ),
        
        selectInput(
          "year",
          "Ano de realização",
          choices = vetor_year(performance_by_first_language)
        ),
        
        selectInput(
          "type",
          "Tipo do teste",
          choices = vetor_type(performance_by_first_language)
        )
        
      ),
      
      # PÁGINA 3 - MOTIVAÇÕES
      "pagina_3" = tagList(
        
        selectInput(
          "reason",
          "Motivação para realizar o teste",
          choices = vetor_reason(demo_by_reasons)
        ),
        
        selectInput(
          "year",
          "Ano de realização",
          choices = vetor_year(demo_by_reasons)
        ),
        
        selectInput(
          "type",
          "Tipo do teste",
          choices = vetor_type(demo_by_reasons)
        )
      ),
      
      #PÁGINA 4 - box plot continente
      "pagina_4" = tagList(
        
        selectInput(
          "part_continente",
          "Parte do teste",
          choices = sort(unique(performance_by_nationality$part))
        ),
        
        selectInput(
          "year_continente",
          "Ano de realização",
          choices = sort(unique(performance_by_nationality$year))
        ),
        
        selectInput(
          "type_continente",
          "Tipo do teste",
          choices = sort(unique(performance_by_nationality$type))
        )
        
      ),
      
      #PAGINA 5 - Distribuições medias acumuladas
      
      "pagina_5" = tagList(
        selectInput(
          "tabela_distribuicao",
          "Tabela de dados",
          choices = c(
            "Nacionalidade" = "nationality",
            "Primeira língua" = "language",
            "Motivações" = "reasons"
          )
        ),
        selectInput(
          "ano_distribuicao",
          "Ano de realização",
          choices = sort(unique(demo_by_nationality$year))
        )
      ),
      
      # PÁGINA 6 - COMPARAÇÕES
      "pagina_6" = tagList(
        
        selectInput(
          "ano_comparacao",
          "Ano de realização",
          choices = sort(unique(performance_by_nationality$year))
        ),
        
        selectInput(
          "tabela_comparacao",
          "Tabela de comparação",
          choices = c(
            "Nacionalidade" = "Nacionalidade",
            "Primeira língua" = "Primeira língua"
          )
        )
        
      ),
      
      #Pagina 7 barras empilhadas por continente
      "pagina_7" = tagList(
        
        selectInput(
          "ano_continente",
          "Ano de realização",
          choices = sort(unique(performance_by_nationality$year))
        ),
        
        selectInput(
          "tipo_continente",
          "Tipo de teste",
          choices = unique(performance_by_nationality$type)
        )
        
      ),
      # Grafico slope
      "pagina_8" = tagList(
        
        selectInput(
          "language_slope",
          "Primeiro idioma:",
          choices = sort(unique(demo_by_first_language$language))
        ),
        
        selectInput(
          "type_slope",
          "Tipo de teste:",
          choices = sort(unique(demo_by_first_language$type))
        )
      ),
      
      #Pagina 9 ranking
      
      "pagina_9" = tagList(
        
        selectInput(
          "tabela_ranking",
          "Escolha o ranking:",
          choices = c(
            "Nacionalidades" = "nationality",
            "Primeiras línguas" = "language"
          )
        )
      ),
      
      #PÁGINA 10 - TABELAS
      "pagina_10" = tagList(
        selectInput(
          "tabela_selecionada",
          "Escolha a tabela:",
          choices = c(
            "demo_by_first_language" = "demo_by_first_language",
            "demo_by_nationality" = "demo_by_nationality",
            "demo_by_reasons" = "demo_by_reasons",
            "performance_by_first_language" = "performance_by_first_language",
            "performance_by_nationality" = "performance_by_nationality"
          )
        ),
        uiOutput("filtros_tabela")
      )
      
    )
    
  })
  ##############
  # ATUALIZAÇÃO DOS FILTROS DE SLOPE
  ##############
  
  observeEvent(input$pagina_atual, {
    
    if (identical(input$pagina_atual, "pagina_8")) {
      
      idiomas <- sort(unique(demo_by_first_language$language))
      
      idioma_inicial <- idiomas[1]
      
      dado <- demo_by_first_language %>%
        filter(language == idioma_inicial)
      
      tipos <- sort(unique(dado$type))
      
      updateSelectInput(
        session,
        "language_slope",
        choices = idiomas,
        selected = idioma_inicial
      )
      
      updateSelectInput(
        session,
        "type_slope",
        choices = tipos,
        selected = tipos[1]
      )
      
    }
    
  }, ignoreInit = TRUE)
  
  observeEvent(input$language_slope, {
    
    req(input$language_slope)
    
    dado <- demo_by_first_language %>%
      filter(language == input$language_slope)
    
    tipos <- sort(unique(dado$type))
    
    tipo_atual <- isolate(input$type_slope)
    
    if (is.null(tipo_atual) || !(tipo_atual %in% tipos)) {
      tipo_atual <- tipos[1]
    }
    
    updateSelectInput(
      session,
      "type_slope",
      choices = tipos,
      selected = tipo_atual
    )
    
  }, ignoreInit = TRUE)
  
  ##############
  # ATUALIZAÇÃO DOS FILTROS DE DESEMPENHO
  ##############
  
  observeEvent(
    list(input$pagina_atual, input$nationality, input$language),
    {
      
      # GRÁFICO 1 - NACIONALIDADE
      if (identical(input$pagina_atual, "pagina_1") &&
          !is.null(input$nationality)) {
        
        dado <- performance_by_nationality %>%
          filter(nationality == input$nationality)
        
        # GRÁFICO 2 - PRIMEIRA LÍNGUA
      } else if (identical(input$pagina_atual, "pagina_2") &&
                 !is.null(input$language)) {
        
        dado <- performance_by_first_language %>%
          filter(language == input$language)
        
      } else {
        return()
      }
      
      # Evita atualizar os filtros se não houver dados
      if (nrow(dado) == 0) return()
      
      # Opções disponíveis para o país ou idioma selecionado
      anos <- sort(unique(as.character(dado$year)))
      tipos <- sort(unique(as.character(dado$type)))
      
      # Preserva a seleção atual, se ainda for válida
      ano_atual <- isolate(input$year)
      tipo_atual <- isolate(input$type)
      
      if (is.null(ano_atual) || !(ano_atual %in% anos)) {
        ano_atual <- anos[1]
      }
      
      if (is.null(tipo_atual) || !(tipo_atual %in% tipos)) {
        tipo_atual <- tipos[1]
      }
      
      # Atualiza o filtro de ano
      updateSelectInput(
        session,
        "year",
        choices = anos,
        selected = ano_atual
      )
      
      # Atualiza o filtro de tipo
      updateSelectInput(
        session,
        "type",
        choices = tipos,
        selected = tipo_atual
      )
      
    },
    ignoreInit = FALSE
  )
  
  
  output$filtros_tabela <- renderUI({
    
    req(input$tabela_selecionada)
    
    dado <- switch(
      input$tabela_selecionada,
      "demo_by_first_language" = demo_by_first_language,
      "demo_by_nationality" = demo_by_nationality,
      "demo_by_reasons" = demo_by_reasons,
      "performance_by_first_language" = performance_by_first_language,
      "performance_by_nationality" = performance_by_nationality
    )
    
    filtros <- list()
    
    if ("type" %in% names(dado)) {
      filtros <- append(filtros, list(
        selectInput("filtro_type", "Tipo:",
                    choices = c("Todos" = "", sort(unique(dado$type))))
      ))
    }
    
    if ("language" %in% names(dado)) {
      filtros <- append(filtros, list(
        selectInput("filtro_language", "Idioma:",
                    choices = c("Todos" = "", sort(unique(dado$language))))
      ))
    }
    
    if ("nationality" %in% names(dado)) {
      filtros <- append(filtros, list(
        selectInput("filtro_nationality", "Nacionalidade:",
                    choices = c("Todos" = "", sort(unique(dado$nationality))))
      ))
    }
    
    if ("reason" %in% names(dado)) {
      filtros <- append(filtros, list(
        selectInput("filtro_reason", "Razão:",
                    choices = c("Todos" = "", sort(unique(dado$reason))))
      ))
    }
    
    if ("continent" %in% names(dado)) {
      filtros <- append(filtros, list(
        selectInput("filtro_continent", "Continente:",
                    choices = c("Todos" = "", sort(unique(na.omit(dado$continent))))
        )
      ))
    }
    
    if ("year" %in% names(dado)) {
      filtros <- append(filtros, list(
        selectInput("filtro_year", "Ano:",
                    choices = c("Todos" = "", sort(unique(dado$year))))
      ))
    }
    
    do.call(tagList, filtros)
  })
  
  #funçãp para filtrar dados da tabela
  
  dados_tabela_filtrados <- reactive({
    
    req(input$tabela_selecionada)
    
    dado <- switch(
      input$tabela_selecionada,
      "demo_by_first_language" = demo_by_first_language,
      "demo_by_nationality" = demo_by_nationality,
      "demo_by_reasons" = demo_by_reasons,
      "performance_by_first_language" = performance_by_first_language,
      "performance_by_nationality" = performance_by_nationality
    )
    
    # Aplica somente filtros cujas colunas existem na tabela
    filtros <- list(
      type = input$filtro_type,
      language = input$filtro_language,
      nationality = input$filtro_nationality,
      reason = input$filtro_reason,
      continent = input$filtro_continent,
      year = input$filtro_year
    )
    
    for (coluna in names(filtros)) {
      
      valor <- filtros[[coluna]]
      
      if (
        coluna %in% names(dado) &&
        !is.null(valor) &&
        valor != ""
      ) {
        
        dado <- dado %>%
          filter(.data[[coluna]] == valor)
        
      }
    }
    
    dado
  })
  
  
  #
  output$tabela_dados <- DT::renderDT({
    
    DT::datatable(
      dados_tabela_filtrados(),
      options = list(
        pageLength = 10,
        scrollX = TRUE,
        language = list(
          search = "Pesquisar:",
          lengthMenu = "Mostrar _MENU_ registros",
          info = "Mostrando _START_ até _END_ de _TOTAL_ registros",
          paginate = list(
            previous = "Anterior",
            `next` = "Próximo"
          )
        )
      ),
      rownames = FALSE
    )
    
  })
  
  ##############
  
  # conteúdo das páginas
  
  ##############
  
  output$conteudo_pagina <- renderUI({
    
    req(input$pagina_atual)
    
    numero <- as.integer(
      sub("pagina_", "", input$pagina_atual)
    )
    
    titulo <- paginas[[input$pagina_atual]]
    #subtitulo <- subtitulos[[input$pagina_atual]]
    descricao <- descricoes[[input$pagina_atual]]
    
    if (input$pagina_atual == "pagina_10") {
      
      tagList(
        h4(titulo),
        
        #h5(subtitulo),
        
        p(
          descricao,
          style = "color: #82909B; font-size: 0.95rem;"
        ),
        
        br(),
        
        card(
          card_header("Visualização da tabela"),
          DT::DTOutput("tabela_dados")
        )
      )
      
    } else {
      
      tagList(
        h4(titulo),
        
        
        #h5(subtitulo),
        
        p(
          descricao,
          style = "color: #82909B; font-size: 0.95rem;"
        ),
        
        
        if (numero %in% c(1, 2)) {
          
          fluidRow(
            column(
              width = 6,
              style = "padding-right: 5px;",
              plotOutput(
                paste0("grafico_", numero),
                height = "450px"
              )
            ),
            
            column(
              width = 6,
              style = "padding-right: px;",
              plotOutput(
                paste0("grafico_", numero, "_distribuicao"),
                height = "450px"
              )
            )
          )
          
        } else {
          
          plotOutput(
            paste0("grafico_", numero),
            height = "550px"
          )
          
        }
      )
      
    }
    
  })
  
  
  ##############
  
  # criaçao dos espaços de gráficos (feita de maneira que não ocupa muitas linhas)
  
  ##############
  
  for (i in 1:10) {
    
    local({
      
      pagina <- i
      
      id <- paste0("grafico_", pagina)
      
      output[[id]] <- renderPlot({
        
        if (pagina == 1) {
          
          req(input$nationality, input$type, input$year)
          
          grafico_1(
            tipo = input$type,
            nacionalidade = input$nationality,
            ano = input$year
          )
          
        } else if (pagina == 2) {
          
          req(input$language, input$type, input$year)
          
          grafico_2(
            tipo = input$type,
            linguagem = input$language,
            ano = input$year
          )
          
        } else if (pagina == 3) {
          
          req(input$reason, input$type, input$year)
          
          grafico_3(
            tipo = input$type,
            motivo = input$reason,
            ano = input$year
          )
          
          
        } else if (pagina == 4) {
          
          req(
            input$part_continente,
            input$year_continente,
            input$type_continente
          )
          
          grafico_4(
            parte = input$part_continente,
            ano = input$year_continente,
            tipo = input$type_continente
          )
          
        } else if (pagina == 5) {
          req(input$tabela_distribuicao, input$ano_distribuicao)
          
          grafico_5(
            ano = input$ano_distribuicao,
            tabela = input$tabela_distribuicao
          )
          
        }
        
        else if (pagina == 6) {
          
          req(
            input$ano_comparacao,
            input$tabela_comparacao
          )
          
          grafico_6(
            ano = input$ano_comparacao,
            tabela = input$tabela_comparacao
          ) 
          
        }else if (pagina == 7){
          grafico_7(
            ano = input$ano_continente,
            tipo = input$tipo_continente
          )
        } else if (pagina == 8) {
          
          req(
            input$language_slope,
            input$type_slope
          )
          
          grafico_slope(
            linguagem = input$language_slope,
            tipo = input$type_slope
          )
          
        } else if (pagina == 9) {
          
          req(input$tabela_ranking)
          
          grafico_9(
            tabela = input$tabela_ranking
          )
          
        } else if (pagina == 10) {
          req(input$tabela_distribuicao, input$ano_distribuicao)
          
          grafico_5(
            ano = input$ano_distribuicao,
            tabela = input$tabela_distribuicao
          ) 
        }
      })
      
      if (pagina == 1) {
        
        output$grafico_1_distribuicao <- renderPlot({
          
          req(input$nationality, input$type, input$year)
          
          grafico_1_distribuicao(
            tipo = input$type,
            nacionalidade = input$nationality,
            ano = input$year
          )
          
        })
        
      } else if (pagina == 2) {
        
        output$grafico_2_distribuicao <- renderPlot({
          
          req(input$language, input$type, input$year)
          
          grafico_2_distribuicao(
            tipo = input$type,
            linguagem = input$language,
            ano = input$year
          )
          
        })
        
      }
      
    })
    
  }
  
}


##############

# execução

##############

shinyApp(
  ui = ui,
  server = server
)


