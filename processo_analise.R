# Esse documento segue o procedimento expresso no arquivo "metodologia", ele serve para preparar as informações
# que serão usadas em analise.R e em visualizacao.R

library(tidyverse)
library(tidytuesdayR)
library(skimr)
library(dplyr)

### Parte de carregar os dados do tidytuesday (foi feito a partir do código disponibilizado no site)

#demo_by_first_language <- readr::read_csv('https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2026/2026-08-18/demo_by_first_language.csv')
#demo_by_nationality <- readr::read_csv('https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2026/2026-08-18/demo_by_nationality.csv')
#demo_by_reasons <- readr::read_csv('https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2026/2026-08-18/demo_by_reasons.csv')
#performance_by_first_language <- readr::read_csv('https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2026/2026-08-18/performance_by_first_language.csv')
#performance_by_nationality <- readr::read_csv('https://raw.githubusercontent.com/rfordatascience/tidytuesday/main/data/2026/2026-08-18/performance_by_nationality.csv')

### Aqui foram gerados os arquivos csv, que depois foram movidos para a pasta dados

# write.csv(demo_by_first_language, "demo_by_first_language.csv", row.names = FALSE)
# write.csv(demo_by_nationality, "demo_by_nationality.csv", row.names = FALSE)
# write.csv(demo_by_reasons, "demo_by_reasons.csv", row.names = FALSE)
# write.csv(performance_by_first_language, "performance_by_first_language.csv", row.names = FALSE)
# write.csv(performance_by_nationality, "performance_by_nationality.csv", row.names = FALSE)

demo_by_first_language <- read.csv("dados/demo_by_first_language.csv")
demo_by_nationality <- read.csv("dados/demo_by_nationality.csv")
demo_by_reasons <- read.csv("dados/demo_by_reasons.csv")
performance_by_first_language <- read.csv("dados/performance_by_first_language.csv")
performance_by_nationality <- read.csv("dados/performance_by_nationality.csv")

###################################
#                                 #
# PARTE 1 - Estrutura dos bancos  #
#                                 #
###################################

## 1.1 - verificar a quantia de linhas e colunas
# eu também poderia usar dim(banco_de_dados), mas preferi deixar organizado dessa forma
data.frame(
  Banco = c(
    "demo_by_first_language",
    "demo_by_nationality",
    "demo_by_reasons",
    "performance_by_first_language",
    "performance_by_nationality"
    ),
  Linhas = c(
    nrow(demo_by_first_language),
    nrow(demo_by_nationality),
    nrow(demo_by_reasons),
    nrow(performance_by_first_language),
    nrow(performance_by_nationality)
    ),
  Colunas = c(
    ncol(demo_by_first_language),
    ncol(demo_by_nationality),
    ncol(demo_by_reasons),
    ncol(performance_by_first_language),
    ncol(performance_by_nationality)
  ))

## 1.2 - Verificar as informações disponíveis em cada tabela
names(demo_by_first_language)
names(demo_by_nationality)
names(demo_by_reasons)
names(performance_by_first_language)
names(performance_by_nationality)


## 1.3 - verificar os tipos de cada variável (importante para evitar erros futuros no código)
# Ao analisar essa seção é possível notar que o "year" e "band" estão registrados como "character".
# As únicas variáveis numéricas são percent e score.
str(demo_by_first_language)
str(demo_by_nationality)
str(demo_by_reasons)
str(performance_by_first_language)
str(performance_by_nationality)


## 1.4 - Como as linhas são organizadas em cada tabela
# O resultado já mostra que não são observações individuais, mas valores médios por país, lingua ou razões.
head(demo_by_first_language, 15)
head(demo_by_nationality, 15)
head(demo_by_reasons, 15)
head(performance_by_first_language, 15)
head(performance_by_nationality, 15)


## 1.5 - Analises mais específicas, para entender a organização dos dados.

# Fizemos isso para entender quais os diferentes valores analisados.
demo_by_nationality %>%         #basta trocar no nome da tabela para analisar a próxima
  distinct(nationality)          #foram analisadas todas as variáveis de cada tabela


# Verificando como as demografias foram organizadas e comparando com Desempenhos
# Usando o exemplo, pode-se ver que Japonês na tabela demo_by_language tem 72 linhas, organizadas por Year, type e Band
# Enquanto isso, performance tem 30 linhas e é organizada por Year, type e part (listening, reading, etc)
demo_by_first_language %>%
  filter(language == "Japanese")
performance_by_first_language %>%
  filter(language == "Japanese")

# Aqui o teste por nacionalidade, usando outro país específico.
# Posteriormente fiz demo_by_nationality com Japão e percebi que o Brasil tem menos linhas devido a divisão de tipos.
demo_by_nationality %>%     
  filter(nationality == "Brazil")
performance_by_nationality %>%
  filter(nationality == "Brazil")

#----------------------------------------------------------------------------------------------------------------------#
###       Conclusão da parte 1        ###  

# Tivemos a ideia inicial de dividir ambos os bancos em dois grupos:

# Grupo A — Dados demográficos
      # demo_by_first_language, demo_by_nationality, demo_by_reasons
# Grupo B — Desempenho
      # performance_by_first_language, performance_by_nationality

# demo é organizado por país, ano, type e band. (em linguas, é linguagem ao invés de país)
# performance é organizado por país, ano, type e part. (em linguas, é por linguagem ao invés de país)
# nem todos os países tem a mesma quantia de valores. Alguns tem menos types, por exemplo.

#----------------------------------------------------------------------------------------------------------------------#


###################################
#                                 #
# PARTE 2 - Qualidade dos dados   #
#                                 #
###################################


# 2.1 - Verificar valores vazios
colSums(is.na(demo_by_first_language))
colSums(is.na(demo_by_nationality))
colSums(is.na(demo_by_reasons))
colSums(is.na(performance_by_first_language))
colSums(is.na(performance_by_nationality))

## 2.2 - Verificar valores inseridos duas vezes
sum(duplicated(demo_by_first_language))
sum(duplicated(demo_by_nationality))
sum(duplicated(demo_by_reasons))
sum(duplicated(performance_by_first_language))
sum(duplicated(performance_by_nationality))

## 2.3 - Categorias inconsistentes
# Fiz a mesma coisa que na etapa 1.5, porém dessa vez com outra função (é menor e lista de maneira mais rápida de ver)
# Também verifiquei o year e o band, mas removi do código para não ocupar muito espaço.
unique(demo_by_nationality$type)
unique(demo_by_nationality$nationality)

unique(demo_by_first_language$language)
unique(demo_by_first_language$type)

unique(demo_by_reasons$reason)
unique(demo_by_reasons$type)

unique(performance_by_nationality$part)
unique(performance_by_nationality$type)
unique(performance_by_first_language$part)
unique(performance_by_first_language$type)

## 2.4 - Valores inesperados ou impossíveis.
# Essa primeira parte é para ver se não há nenhum valor além do intervalo correto (percent acima de 1, por exemplo)
summary(demo_by_first_language$percent)
summary(demo_by_nationality$percent)
summary(demo_by_reasons$percent)
summary(performance_by_first_language$score)
summary(performance_by_nationality$score)

# Essa segunda parte é mais específica, serve para ver se as porcentagens estão somando para 1 (que é 100%)
# para nationality, nenhuma fechou exatamente 1. Os valores ficaram como 0.97, 0.98 e 0.99
demo_by_nationality %>%
  group_by(nationality, year, type) %>%
  summarise(
    soma_percent = sum(percent),
    .groups = "drop"
  ) %>%
  arrange(soma_percent)
# Mesmo problema de antes, porém apenas em valores de 0.98 e 0.99
demo_by_first_language %>%
  group_by(language, year, type) %>%
  summarise(
    soma_percent = sum(percent),
    .groups = "drop"
  ) %>%
  arrange(soma_percent)

# "For immigration" fechou 100%, enquanto o resto teve flutuações entre 0.97 e 0.99
demo_by_reasons %>%
  group_by(reason, year, type) %>%
  summarise(
    soma_percent = sum(percent),
    .groups = "drop"
  ) %>%
  arrange(soma_percent)

## 2.5 - Devido a essa questão, optei por testar cada ano (talvez o mais antigo seja o problema)
# Os dois ultimos anos fecham 100% em tudo, mas o de 2022-2023 é inconsistente (fecha 0.99 na media e há flutuações).
demo_by_nationality %>%
  group_by(year, nationality, type) %>%
  summarise(
    soma_percent = sum(percent),
    .groups = "drop"
  ) %>%
  group_by(year) %>%
  summarise(
    menor_soma = min(soma_percent),
    maior_soma = max(soma_percent),
    media_soma = mean(soma_percent),
    .groups = "drop"
  )


# Os dois ultimos anos fecham 100% em tudo, mas o de 2022-2023 é inconsistente (fecha 0.99 na media e há flutuações).
demo_by_first_language %>%
  group_by(year, language, type) %>%
  summarise(
    soma_percent = sum(percent),
    .groups = "drop"
  ) %>%
  group_by(year) %>%
  summarise(
    menor_soma = min(soma_percent),
    maior_soma = max(soma_percent),
    media_soma = mean(soma_percent),
    .groups = "drop"
  )
# Os dois ultimos anos fecham 100% em tudo, mas o de 2022-2023 é inconsistente (fecha 0.99 na media e há flutuações).
demo_by_reasons %>%
  group_by(year, reason, type) %>%
  summarise(
    soma_percent = sum(percent),
    .groups = "drop"
  ) %>%
  group_by(year) %>%
  summarise(
    menor_soma = min(soma_percent),
    maior_soma = max(soma_percent),
    media_soma = mean(soma_percent),
    .groups = "drop"
  )

#----------------------------------------------------------------------------------------------------------------------#
###       Conclusão da parte 2        ###  

# Como não há valores ausentes ou duplicados, fica fácil de trabalhar com as tabelas.

# Percent tem uma incoerencia no ano "2022-2023" para todas as tabelas, então se forem feitos gráficos, será necessário
# ter isso em mente para evitar imprecisões.

#----------------------------------------------------------------------------------------------------------------------#


##########################################
#                                        #
#  PARTE 3 - Distribuição das variáveis  #
#                                        #
##########################################

## 3.1 - Frequência das categorias
# Essa primeira parte é uma revisão do número de observações (semelhante ao que foi feito antes na seção 1.5)
demo_by_nationality %>%       # Há 58 países
  distinct(nationality) %>%
  nrow()
  
demo_by_first_language %>%       # Há 53 linguagens
  distinct(language) %>%
  nrow()

demo_by_reasons %>%           # Há 11 razões
  distinct(reason) %>%
  nrow()

# Aqui é para reunir os dados e contar as diferentes combinações
# Pode-se ver que no ano de 2024-2025 houve um aumento de numero de observações em nationality (demo e performance).
# O resto continua estável.
demo_by_nationality %>%
  distinct(nationality, year, type) %>%
  count(year, type)

demo_by_first_language %>%
  distinct(language, year, type) %>%
  count(year, type)

demo_by_reasons %>%
  distinct(reason, year, type) %>%
  count(year, type)

performance_by_first_language %>%
  distinct(language, year, type) %>%
  count(year, type)

performance_by_nationality %>%
  distinct(nationality, year, type) %>%
  count(year, type)

#Resolvi verificar a distribuição de valores. Como há 3 anos e 2 tipos de teste, o máximo de um país ou linguagem é 6.
# Por exemplo, há 1 país Japão que aparece em 3 anos e em 2 tipos de teste, logo a contagem é 1 x 2 x 3 = 6.
# Ao mesmo tempo, pode haver um país que aparece apenas em 2 anos e em 1 teste, resultando em 1 X 1 X 2 = 2.
demo_by_nationality %>%
  distinct(nationality, year, type) %>%
  count(nationality, sort = TRUE)

demo_by_first_language %>%
  distinct(language, year, type) %>%
  count(language, sort = TRUE)

performance_by_nationality %>%
  distinct(nationality, year, type) %>%
  count(nationality, sort = TRUE)

#Após isso, resolvi pegar um país com o resultado 1 em demo_by_nationality para avaliar (apenas 1 ano e 1 tipo de teste).
# A Tunisia tem apenas 12 linhas e todas são de 2023 e general training. É diferente de países como o Brasil (48 linhas).
demo_by_nationality %>%
  filter(nationality == "Tunisia")
# Em seguida fiz a mesma coisa com performance, para entender como os dados se comportam.
# A Tunisia acaba tendo 5 linhas (por ter Resultado = 1), enquanto o Brasil fica com 20 (por ter resultado = 4).
performance_by_nationality %>%
  filter(nationality == "Tunisia")
#Aqui resolvi fazer o mesmo com a linguagem, para comparar.
# A lingua Mongol tem 24 observações, enquanto a lingua portuguesa tem 72. Mongol tem apenas academic e de dois anos (resultado = 2).
demo_by_first_language %>%
  filter(language == "Mongolian")
# Ao fazer a comparação com performance, o padrão se repete. Mongol acaba sendo 10 (2x5 = 10), enquanto português é 30 (resultado = 6)
performance_by_first_language %>%
  filter(language == "Mongolian")


## 3.2 - Distribuição das pontuações
# Verificar se cada faixa de valores é disponível para cada país.
# Importante destacar que isso não mede o quanto cada aparece. Um país pode ter band 4 com percent = 0.00.
# Repeti o processo para demo_by_first_language e para demo_by_reasons, o resultado foi semelhante
demo_by_nationality %>%
  distinct(nationality, band) %>%
  count(band, sort = FALSE)
# Nas tabelas de performance o resultado é um pouco diferente, pois score é número contínuo, então há mais variância por país
# Portanto não vale a pena aplicar o mesmo teste, sendo melhor aplicar summary e outras maneiras.
performance_by_first_language %>%
  distinct(language, score) %>%
  count(score, sort = FALSE)

# Essa seção é uma forma de ver a distribuição dos bands, utilizando percent da tabela.
# posteriormente pode-se fazer algo como calcular qual país tem média maior, reunindo por percent e band.
demo_by_nationality %>%
  group_by(band) %>%
  summarise(
    menor_percent = min(percent),
    maior_percent = max(percent),
    media_percent = mean(percent),
    mediana_percent = median(percent),
    .groups = "drop"
  )

# Aqui a verificação com performance, para ver a média geral e medidas centrais
# Ambos tem valores semelhantes, o que pode tornar análises futuras mais interessantes.
summary(performance_by_nationality$score)
summary(performance_by_first_language$score)

# Forma de comparar utilizando as etapas dos testes. Foi perguntado em prompt como fazer.
# Aqui as diferenças entre ambas as tabelas se tornam mais evidentes. Principalmente pela separação de part e pelo desvio-padrão.
performance_by_nationality %>%        #basta trocar nationality por first_language para exibir os outros resultados
  group_by(part) %>%
  summarise(
    minimo = min(score),
    q1 = quantile(score, 0.25),
    mediana = median(score),
    media = mean(score),
    q3 = quantile(score, 0.75),
    maximo = max(score),
    desvio_padrao = sd(score),
    .groups = "drop"
  )

#----------------------------------------------------------------------------------------------------------------------#
###       Conclusão da parte 3        ###  

# Essa análise foi importante para entender melhor o comportamento da tabela e distinguir os países. Como alguns tem menos
# observações e anos, deve-se ter isso em mente quando desenvolver visualizações e analises na próxima etapa. 

# Por exemplo, não faz sentido comparar o desempenho em 3 anos entre o Brasil e um país que tem dados em apenas 1.

# Além disso, os resultados nas tabelas do grupo de demografias e no grupo de performances são razoáveis para começar a 
# pensar em diferentes tipos de visualização (boxplots, histogramas, etc)

#----------------------------------------------------------------------------------------------------------------------#

##########################################
#                                        #
#  PARTE 4 - Relações entre variáveis    #
#                                        #
##########################################

# Essa etapa é o momento em que irá se analisar qual a relação entre os dados e tabelas, além de preparar para as 
# visualizações do dashboard. 

# É importante relembrar que demos representam a proporção de cada faixa de desempenho para o país (ou lingua ou razão),
# enquanto performance representa qual o desempenho do país em cada etapa do teste.
# Ambos são dividos por ano e tipo (teste academico ou geral).
#Por exemplo, o país A pode ter desempenho melhor que o B, mas ter notas menores no listening.

# As analises dessa seção foram listadas no arquivo "registro de analises". As ideias foram propostas após as outras etapas

#-----------------------------#
#  ANÁLISES APENAS COM DEMO_  # 
#-----------------------------#

## Análise 1 - Distribuição de bandas por primeiro idioma
# Antes de começar, há alguns detalhes importantes:
    # Como visto anteriormente, os dados fornecidos são desiguais (algumas linguas só tem dados de 2022-2023, por exemplo);
    # Algumas linguas só fazem 1 tipo em determinados anos;
# Por causa disso, foi optado por selecionar as analises da seguinte forma:
    # Comparar desempenhos em cada ano divididos por tipo de teste;
    # Listar as línguas disponíveis em cada analise;
    # Para as linguas que tem todos os anos com valores preenchidos, há uma comparação entre elas (dividida por type).

#EXEMPLO, ALTERAR POSTERIORMENTE E DEIXAR MAIS 'NOSSO'
analise_2022_academic <- demo_by_first_language %>%
  filter(
    year == "2022-2023",
    type == "Academic"
  )

unique(analise_2022_academic$language)

ranking_2022_academic <- analise_2022_academic %>%
  filter(band %in% c("7", "7.5", "8", "8.5", "9")) %>%
  group_by(language) %>%
  summarise(
    percent_bandas_altas = sum(percent),
    .groups = "drop"
  ) %>%
  mutate(
    percent_bandas_altas = percent_bandas_altas * 100
  )

ranking_2022_academic %>%
  slice_max(
    order_by = percent_bandas_altas,
    n = 10,
    with_ties = FALSE
  ) %>%
  arrange(desc(percent_bandas_altas))

ranking_2022_academic %>%
  slice_min(
    order_by = percent_bandas_altas,
    n = 10,
    with_ties = FALSE
  ) %>%
  arrange(percent_bandas_altas)


## Análise 2 - Distribuição das bandas por nacionalidade

