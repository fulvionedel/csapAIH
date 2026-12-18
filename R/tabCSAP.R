#' @title Tabular Condições Sensíveis à Atenção Primária (CSAP)
#' @aliases tabCSAP
#' @family csapAIH
#'
#' @description Tabular Condições Sensíveis à Atenção Primária (CSAP) segundo a Lista Brasileira de Internações por Condições Sensíveis à Atenção Primária, em suas duas versões. Usa por padrão a lista da portaria ministerial, com 19 grupos de causa, (Brasil, 2008) e permite o uso da lista com 20 grupos de causa (Alfradique et al., 2009), recomendada pela Organização Panamericana da Saúde (OPS, 2013).
#'
#' @param data O banco de dados contendo a variável com os grupos de causa CSAP (v. o argumento \code{x}, a seguir), se este for o caso.
#' @param x Um vetor da classe \code{factor} com os grupos de causa CSAP, nomeados de acordo com o resultado da função \code{\link{csapAIH}}. Esse vetor não precisa ser gerado pela função \code{\link{csapAIH}}, mas os grupos de causa devem estar rotulados da mesma forma e, se for um fator, ordem que na função, isto é, "g01", "g02", ..., "g19" ou "g20". Se a variável for um vetor no espaço de trabalho ou se a chamada já a referir com o banco a que pertence, como em \code{banco$variavel}, então o argumento \code{data} deve estar vazio e \code{x} deve ser explicitamente nomeado, como em \code{x = vetor} ou \code{x = banco$variavel}.
#' @param digits número de decimais para o arredondamento (com \code{\link{round}}).
#' @param lang idioma em que se apresentam os nomes dos grupos; pode ser: "pt.ca" (default) para nomes em português com acentos; "pt.sa" para nomes em português sem acentos; "en" para nomes em inglês; ou "es" para nomes em castelhano.
#' @param format A tabela deve ser formatada para impressão? (default = FALSE).
#'
#' @return Uma tabela com a frequência absoluta dos grupos de causa e sua distribuição proporcional sobre o total de internações e sobre o total de ICSAP.
#'
#' @seealso \code{\link{csapAIH}}, \code{\link{nomesgruposCSAP}}
#'
#' @references
#' Brasil. Ministério da Saúde. Secretaria de Atenção à Saúde. Portaria No 221, de 17 de abril de 2008. \url{http://bvsms.saude.gov.br/bvs/saudelegis/sas/2008/prt0221_17_04_2008.html}
#'
#' Alfradique ME, Bonolo P de F, Dourado I, Lima-Costa MF, Macinko J, Mendonça CS, et al. Internações por condições sensíveis à atenção primária: a construção da lista brasileira como ferramenta para medir o desempenho do sistema de saúde (Projeto ICSAP - Brasil). Cad Saude Publica. 2009 Jun;25(6):1337–49. Available from: http://www.scielo.br/pdf/csp/v25n6/16.pdf
#'
#' Organización Panamericana de la Salud (OPS). Plan estratégico de la OPS 2014-2019. En pro de la salud: Desarrollo sostenible y equidad". OPS, editor. Washington; 2013. 162 p. Available from: www.paho.org/hq/index.php?option=com_docman&task=doc_download&gid=23052&Itemid=270&lang=es.
#'
#' @examples
#' data("aih500")
#' csaps <- csapAIH(aih500)
#' csaps$grupo2 <- as.character(csaps$grupo)
#' csaps |>
#'   tabCSAP(grupo2)
#' aih500 |>
#'   csapAIH() |>
#'   tabCSAP(lang = "pt.sa")
#' csapAIH(aih500) |>
#'   tabCSAP(lang = "en")
#' csapAIH(aih500, lista = "Alfradique") |>
#'   tabCSAP(lang = "es")
#' tabCSAP(x = csapAIH(aih500)$grupo)
#' csapAIH(aih500) |>
#'   tabCSAP(x = grupo)
#'
#' @export
#'
tabCSAP <- function(data, x, digits = 2, lang = "pt.ca", format = FALSE){
  if(missing(data)) { data <- NULL }
  if(!is.null(data)) {
    if("grupo" %in% names(data)) {
      x <- data[['grupo']]
    } else {
      x <- data[[x]]
    }
  }
  ngrupos <- length(table(x))
  if(ngrupos == 20) lista = "MS" else
    if(ngrupos == 21) lista = "Alfradique" else
      if(ngrupos < 20) lista = lista
  tabelagrupos <- stats::addmargins(table(x))

  somacsap  <- sum(tabelagrupos[1:ngrupos-1]) # total de internações por CSAP
  psomacsap <- somacsap / sum(table(x))*100 # % de CSAP sobre o total de internações
  proptotal <- tabelagrupos/tabelagrupos['Sum']*100
  proptotal <- c( proptotal[1:(ngrupos-1)],
                 totalcsap = psomacsap,
                 proptotal[ngrupos] )
  propcsap     <- prop.table(tabelagrupos[1:ngrupos-1])*100
  tabelagrupos <- c( tabelagrupos[1:ngrupos-1],
                     "Total CSAP" = somacsap,
                     tabelagrupos[ngrupos + 0:1]
                     # tabelagrupos[20:21]
                     )

  substr(names(tabelagrupos)[ngrupos+1], 1,1) <- "N"

  nomesgrupos <- nomesgruposCSAP(lang = lang, lista = lista)
  # nomesgrupos <- groupnamesCSAP(lang = lang)
  names(tabelagrupos)[ngrupos + 1:2] <- c("N\u00e3o-CSAP",
                                          "Total de interna\U00E7\u00F5es")

  if (lang == "en") {
    names(tabelagrupos)[ngrupos + 0:2] <- c("ACSC",
                                    "Non ACSC",
                                    "TOTAL hospitalizations")
    # names(tabelagrupos)[20:22] <- c("PHCSC",
    #                                 "Not PHCSC",
    #                                 "Total admissions")
  }
  if (lang == "es") {
    names(tabelagrupos)[ngrupos + 1:2] <- c("No-CSAP", "Total de ingresos")
    }
  if (lang == "pt.sa") {
      names(tabelagrupos)[ngrupos + 1:2] <- c("Nao-CSAP", "Total de internacoes")
    }

  nomes = c(nomesgrupos, names(tabelagrupos)[ngrupos + 0:2])

  if (format == FALSE) {
    tab <- cbind(casos = tabelagrupos,
                 perctot = round(c(proptotal, sum(proptotal[ngrupos + 0:1])), digits),
                 percsap = round(c(propcsap, sum(propcsap), NA, NA), digits))
    tab <- as.data.frame(tab)
    rownames(tab) <- NULL
    tab$grupo <- nomes
    tab <- tab[,c(4,1:3)]
    return(tab)
    }
  if (format == TRUE) {
    if (lang == "en") {
        proptotal = formatC(proptotal, digits = digits, format = "f")
        propcsap  = formatC(propcsap,  digits = digits, format = "f")
        tabelagrupos.formatada = cbind(Group = nomes,
                                       Cases = formatC(tabelagrupos,
                                                       digits = 0,
                                                       big.mark = ",",
                                                       format = "f"),
                                       "Total %" = c(proptotal, 100),
                                       "ACSC %" = c(propcsap, 100, rep('--',2))
        )
      } else if (lang != "en") {
        tabelagrupos.formatada =
          suppressWarnings(
            formatC(tabelagrupos, big.mark = ".", format = "d")
          )
        proptotal =
          suppressWarnings(
            formatC(proptotal, digits = digits, format = "f", decimal.mark = ",")
          )
        propcsap =
          suppressWarnings(
            formatC(propcsap, digits = digits, format = "f", decimal.mark = ",")
          )
        tabelagrupos.formatada = cbind(Grupo = nomes,
                                       Casos = tabelagrupos.formatada,
                                       "% Total" = c(proptotal, 100),
                                       "% CSAP" = c(propcsap, 100,
                                                    rep('--',2))
        )
      }
      rownames(tabelagrupos.formatada) <- NULL
      tabelagrupos.formatada <- as.data.frame(tabelagrupos.formatada)
      return(tabelagrupos.formatada)
  }
}
