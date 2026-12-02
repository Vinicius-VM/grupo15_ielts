#construção dos graficos usados no trabalho
# Fica mais fácil separando do arquivo de analise, pois esse serve para oferecer diretamente as visualizações

#Função para pradonizar o tema dos graficos

tema_graficos <- function() {
  theme_bw() +
    theme(
      axis.title = element_text(size = 14, color = "black"),
      axis.text = element_text(size = 12, color = "black"),
      legend.title = element_text(size = 13, color = "black"),
      legend.text = element_text(size = 12, color = "black"),
      plot.title = element_text(size = 17, color = "black")
    )
}


# GRÁFICO 1 - NACIONALIDADE

grafico_1 <- function(tipo, nacionalidade, ano) {
  
  dado <- performance_by_nationality %>%
    filter(
      type == tipo,
      nationality == nacionalidade,
      year == ano
    )
  
  grafico <- dado %>%
    ggplot(aes(x = part, y = score)) +
    geom_col(fill = "#3498DB", width = 0.7) +
    labs(
      x = "Parte do teste",
      y = "Nota",
      title = paste("Desempenho por nacionalidade:", nacionalidade)
    ) + 
    tema_graficos()
  
  return(grafico)
}

# GRÁFICO 1.1 - DISTRIBUIÇÃO POR NACIONALIDADE

grafico_1_distribuicao <- function(tipo, nacionalidade, ano) {
  
  dado <- demo_by_nationality %>%
    filter(
      type == tipo,
      nationality == nacionalidade,
      year == ano
    )
  
  grafico <- dado %>%
    ggplot(aes(x = band, y = percent)) +
    geom_col(fill = "#3498DB") +
    labs(
      x = "Faixa de pontuação",
      y = "Percentual",
      title = paste("Distribuição das pontuações:", nacionalidade)
    ) +
    scale_y_continuous(
      labels = scales::label_percent()
    ) +
    tema_graficos()
  
  return(grafico)
}

# GRÁFICO 2 - LINGUAGEM

grafico_2 <- function(tipo, linguagem, ano) {
  
  dado <- performance_by_first_language %>%
    filter(
      type == tipo,
      language == linguagem,
      year == ano
    )
  
  grafico <- dado %>%
    ggplot(aes(x = part, y = score)) +
    geom_col(fill = "#3498DB", width = 0.7) +
    labs(
      x = "Parte do teste",
      y = "Nota",
      title = paste("Desempenho por primeira língua:", linguagem)
    ) + 
    tema_graficos()
  
  return(grafico)
}

# GRÁFICO 2.1 - DISTRIBUIÇÃO POR LINGUAGEM
grafico_2_distribuicao <- function(tipo, linguagem, ano) {
  
  dado <- demo_by_first_language %>%
    filter(
      type == tipo,
      language == linguagem,
      year == ano
    )
  
  grafico <- dado %>%
    ggplot(aes(x = band, y = percent)) +
    geom_col(fill = "#3498DB") +
    labs(
      x = "Faixa de pontuação",
      y = "Percentual",
      title = paste("Distribuição das pontuações:", linguagem)
    ) +
    scale_y_continuous(labels = scales::label_percent()) +
    tema_graficos()
  
  return(grafico)
}

# GRÁFICO 3 - MOTIVAÇÕES

grafico_3 <- function(tipo, motivo, ano) {
  
  dado <- demo_by_reasons %>%
    filter(
      type == tipo,
      reason == motivo,
      year == ano
    )
  
  grafico <- dado %>%
    ggplot(aes(x = band, y = percent)) +
    geom_col(fill = "#3498DB") +
    labs(
      x = "Nota (Band)",
      y = "Porcentagem",
      title = "Distribuição das notas por motivo"
    ) +
    scale_y_continuous(
      labels = scales::label_percent()
    )+
    tema_graficos()
  
  return(grafico)
}


# GRÁFICO 4 - DESEMPENHO POR CONTINENTE

grafico_4 <- function(parte, ano, tipo) {
  
  dado <- performance_by_nationality %>%
    filter(
      part == parte,
      year == ano,
      type == tipo,
      !is.na(continent),
      !is.na(score)
    )
  
  grafico <- dado %>%
    ggplot(aes(
      x = continent,
      y = score,
      fill = continent
    )) +
    geom_boxplot() +
    labs(
      x = "Continente",
      y = "Nota",
      title = "Distribuição das notas por continente"
    ) +
    scale_y_continuous(breaks = 0:9) +
    coord_cartesian(ylim = c(0, 9)) +
    tema_graficos()
  # theme(
  #   legend.position = "none"
  # )
  
  return(grafico)
}

#Grafico 5 - distribuição media acumulada
grafico_5 <- function(ano, tabela) {
  
  dado <- switch(
    tabela,
    "nationality" = demo_by_nationality,
    "language" = demo_by_first_language,
    "reasons" = demo_by_reasons
  )
  
  dado <- dado %>%
    filter(year == ano) %>%
    mutate(
      band_ord = as.numeric(
        dplyr::recode(
          as.character(band),
          "<4" = "3.5"
        )
      )
    ) %>%
    group_by(type, band_ord) %>%
    summarise(
      percent = mean(percent, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    arrange(type, band_ord) %>%
    group_by(type) %>%
    mutate(
      percent_acumulado = cumsum(percent)
    ) %>%
    ungroup()
  
  grafico <- dado %>%
    ggplot(
      aes(
        x = band_ord,
        y = percent_acumulado,
        color = type,
        group = type
      )
    ) +
    geom_step(linewidth = 1.2) +
    scale_color_manual(
      values = c(
        "Academic" = "#3498db",
        "General_Training" = "#db7734"
      )
    ) +
    labs(
      x = "Faixa de pontuação",
      y = "Percentual acumulado",
      color = "Tipo de teste",
      title = "Distribuição acumulada das pontuações"
    ) +
    scale_x_continuous(
      breaks = c(3.5, 4, 4.5, 5, 5.5, 6, 6.5, 7, 7.5, 8, 8.5, 9),
      labels = c("<4", "4", "4.5", "5", "5.5", "6",
                 "6.5", "7", "7.5", "8", "8.5", "9")
    ) +
    scale_y_continuous(
      labels = scales::label_percent(),
    ) +
    coord_cartesian(ylim = c(0, 1)
    ) +
    tema_graficos()
  
  return(grafico)
}



# GRÁFICO 6 - COMPARAÇÃO ENTRE TIPOS DE TESTE

grafico_6 <- function(ano, tabela) {
  
  # Seleciona a tabela
  dado <- switch(
    tabela,
    "Nacionalidade" = performance_by_nationality,
    "Primeira língua" = performance_by_first_language
  )
  
  # Filtra o ano e calcula as médias
  dado <- dado %>%
    filter(year == ano) %>%
    group_by(type, part) %>%
    summarise(
      score = mean(score, na.rm = TRUE),
      .groups = "drop"
    )
  
  # Cria o gráfico
  grafico <- dado %>%
    ggplot(aes(
      x = score,
      y = part,
      fill = type
    ))+
    geom_col(
      position = "dodge",
      width = 0.7
    ) +
    scale_fill_manual(
      values = c(
        "Academic" = "#3498db",
        "General_Training" = "#db7734"
      ) 
    )+
    labs(
      x = "Nota média",
      y = "Parte do teste",
      fill = "Tipo do teste",
      title = "Comparação de desempenho entre tipos de teste"
    ) +
    scale_x_continuous(
      limits = c(0, 9),
      breaks = 0:9
    ) +
    tema_graficos()
  
  return(grafico)
}

#GRÁFICO 7 Barras empilhadas

grafico_7 <- function(ano, tipo) {
  
  dado <- performance_by_nationality %>%
    filter(
      year == ano,
      type == tipo,
      !is.na(continent)
    ) %>%
    group_by(continent, part) %>%
    summarise(
      score = mean(score, na.rm = TRUE),
      .groups = "drop"
    )
  
  grafico <- dado %>%
    ggplot(aes(
      x = continent,
      y = score,
      fill = part
    )) +
    geom_col(position = "dodge", width = 0.7) +
    scale_fill_manual(values = c(
      "listening" = "#1B365D",
      "reading"   = "#2B7BBB",
      "speaking"  = "#4DB6AC",
      "writing"   = "#F5A623",
      "overall"   = "#7A8B99"
    )) +
    labs(
      x = "Continente",
      y = "Nota média",
      fill = "Parte do teste",
      title = "Desempenho por continente e parte do teste"
    ) +
    scale_y_continuous(
      breaks = 0:9
    ) +
    tema_graficos()
  
  return(grafico)
}

#GRÁFICO 8 slope

grafico_slope <- function(linguagem, tipo) {
  
  dado <- demo_by_first_language %>%
    filter(
      language == linguagem,
      type == tipo
    )
  
  dado_linhas <- dado %>%
    group_by(band) %>%
    filter(n() >= 2) %>%
    ungroup()
  
  ggplot(
    dado,
    aes(
      x = year,
      y = percent,
      group = band,
      color = band
    )
  ) +
    geom_line(
      data = dado_linhas,
      linewidth = 1.2
    ) +
    geom_point(size = 3) +
    scale_color_manual(
      values = setNames(
        colorRampPalette(c(
          "#D9E8F0",
          "#72B5BD",
          "#397C91",
          "#292B59"
        ))(length(unique(dado$band))),
        sort(unique(as.character(dado$band)))
      )
    ) +
    labs(
      title = "Evolução da distribuição das bandas ao decorrer dos anos",
      x = "Ano",
      y = "Percentual (%)",
      color = "Banda"
    ) +
    tema_graficos()
}
#GRÁFICO 9 ranking

grafico_9 <- function(tabela) {
  
  if (tabela == "nationality") {
    dado <- performance_by_nationality
    coluna <- "nationality"
    rotulo <- "País"
    
  } else {
    dado <- performance_by_first_language
    coluna <- "language"
    rotulo <- "Primeira língua"
  }
  
  ranking <- dado %>%
    filter(part == "overall") %>%
    group_by(categoria = .data[[coluna]]) %>%
    summarise(
      media = mean(score, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    filter(!is.na(categoria), is.finite(media)) %>%
    slice_max(
      order_by = media,
      n = 10,
      with_ties = FALSE
    ) %>%
    arrange(media) %>%
    mutate(
      categoria = factor(categoria, levels = categoria)
    )
  
  ggplot(
    ranking,
    aes(x = categoria, y = media)
  ) +
    geom_col(
      fill = "#3498DB",
      width = 0.7
    ) +
    geom_text(
      aes(label = round(media, 2)),
      hjust = -0.2,
      color = "white",
      size = 3.5
    ) +
    coord_flip() +
    scale_y_continuous(
      limits = c(0, 9),
      breaks = 0:9,
      expand = expansion(mult = c(0, 0.08))
    ) +
    labs(
      title = paste("Ranking top 10 overall:", rotulo),
      x = NULL,
      y = "Nota média geral"
    ) +
    tema_graficos()
}
