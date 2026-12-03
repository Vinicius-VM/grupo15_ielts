# GRUPO15_IELTS

------------------------------------------------------------------------

### **Descrição do Projeto**

Esse repositório foi produzido como o trabalho de conclusão da disciplina Elementos de Programação para Estatística, CE302. Para efetua-lo, resolvemos utilizar o banco de dados **IELTS exam results**, proveniente da oitava semana de 2026 do Tidytuesday.

Em resumo, o banco reune os dados entre 2022 e 2025 e é dividido em cinco tabelas, reunindo informações como o motivo para realizar o exame, primeiro idioma, nacionalidade, desempenho em cada fase do teste, tipos de exame realizado, entre outros. Além disso, é importante destacar que ele reúne os resultados percentuais e médios de desempenho, portanto as observações não equivalem a observações por indivíduo.

------------------------------------------------------------------------

### Integrantes

-   Vinicius Vazquez Moreira

-   Robson Pavoni

O trabalho contava inicialmente com mais um integrante, porém devido a certos imprevistos, ele precisou abandonar o projeto.

------------------------------------------------------------------------

### Entregas

Vídeo de apresentação

| Elemento              | Link           |
|-----------------------|----------------|
| Vídeo de apresentação | (inserir link) |
| aplicativo Shiny      | [(Shiny)](https://robsonpavoni.shinyapps.io/grupo15_ielts/) |
| Relatório em HTML     | (inserir link) |
| Relatório em PDF      | [(Relatório)](https://github.com/Vinicius-VM/grupo15_ielts/blob/main/relatorio/relatorio.pdf) |

------------------------------------------------------------------------

### Arquitetura do projeto

``` text
grupo15_ielts-/
│
├── README.md
├── IELTS-Data-Analysis.Rproj
│
├── dados/
│   └── (Arquivos .csv importados para o projeto)
│
├── codigos/
│   ├── analise.R
│   ├── visualizacao.R
│   └── processo_analise.R
│
├── anotacoes/
│   ├── anotacoes(importantes).md
│   ├── metodologia.md
│   └── registro_analises.md
│
├── app.R
|
├── www/
│   └── style.css
│
└── relatorio/
    ├── relatorio.qmd 
    ├── relatorio.pdf
    └── config/
        └── (referencias e outros arquivos importantes)
    
    
```

Essa arquitetura é a versão final para organizar o projeto.

O app.R recebe seu design pelo www/style.css, enquanto seus códigos para fornecer os dados já preparados e visualizações são providenciados por analise.R e visualizacao.R, respectivamente. Além disso, o arquivo processo_analise.R é o arquivo responsável por explicar os dados utilizando a metodologia do grupo e fornecer o procedimento padrão de analise deles.

A pasta de anotacoes/ foi feita para organizar como fazer o processo_analise.R, escrever o relatório e como desenvolver os gráficos para o aplicativo. Além disso, o relatório foi inicialmente pensado para ser em outro github, porém mudamos de ideia devido a questões técnicas.

------------------------------------------------------------------------

## Como usar o projeto

Basta abrir o rstudio e instalar os seguintes pacotes:

``` r
install.packages(c(
  "shiny",
  "tidyverse",
  "ggplot2",
  "skimr",
  "knitr",
  "dplyr",
  "DT",
  "quarto",
))
```
Após isso, é necessário abrir o app.R e rodar. Caso não funcione, utilize getwd() no console para garantir que está na pasta correta.

------------------------------------------------------------------------

## Relatório
 O relatório foi feito dentro de sua própria pasta e foi organizado a partir de um template de abnt encontrado na internet (está específicado em suas referências).
 Além disso, ele conta com as seguintes seções:
  - anotar aqui posteriormente
E se propoe a registrar as seguintes análises:
  - anotar aqui posteriormente.

------------------------------------------------------------------------

## Declaração de uso de IA

**Vinicius Vazquez Moreira** - utilizei IA para auxiliar na execução de códigos de análise, css e gráficos. Algumas questões técnicas como revisão de ortografia e organização das etapas contidas no arquivo "metodologia" também foram auxiliadas por IA. Referente a autoria totalmente própria, houve a arquitetura dos arquivos (baseada no trabalho de outra disciplina), as ideias para análise (comparações entre variáveis), o design, escolha dos gráficos utilizados e revisão do projeto. As IAs utilizadas foram o Gemini e o Chatgpt.

**Robson Pavoni** -
