#' @title Procedimentos obstétricos do Sistema de Informação Hospitalar do SUS (SIH/SUS)
#' @aliases proc.obst
#'
#' @description Identifica os registros de hospitalizações por procedimentos obstétricos para internações por eventos não mórbidos (partos etc.) nas bases de dados do SIH/SUS (BD-SIH/SUS) e segundo as opções do usuário, (1) cria uma variável \code{procobst} com a identificação do procedimento, (2) exclui esses registros do banco de dados ou (3) cria um novo banco de dados somente com esses registros.
#'
#' @param x Um banco de dados com os registros da Autorização de Internação Hospitalar (AIH) nos "arquivos reduzidos da AIH" (RD<UFAAMM>.DBC), disponibilizados pelo Departamento de Informática do SUS, o DATASUS.
#'
#' @param procobst.action Argumento da classe caractere, indicando a ação a ser realizada sobre o banco de dados: (1) \code{"exclude"} (default) devolve um banco de dados sem as hospitalizações para procedimentos obstétricos, (2) \code{"extract"} devolve um banco de dados apenas com as internações para procedimentos obstétricos, (3) \code{"identify"} acrescenta ao banco uma variável de classe \code{factor} (\code{procobst}) indicando se a hospitalização foi para a realização de um procedimento obstétrico.
#' @param proc.rea Procedimento realizado, campo (\code{PROC_REA}) no arquivo da AIH.
#' @param language Idioma de apresentação das mensagens e resumo das ações executadas; pode ser "pt" (default) para português ou "en" para inglês.
#'
#' @examples
#' # Atributo "resumo" da operação
#' proc.obst(aih500) |> attr("resumo")
#' # Nº de linhas e colunas em "aih500":
#' c(linhas = nrow(aih500), colunas = ncol(aih500))
#' # Nº de linhas e colunas em "aih500" após a operação padrão de 'proc.obst'
#' # i.e., "exclude":
#' c(linhas = nrow(proc.obst(aih500)), colunas = ncol(proc.obst(aih500)))
#' # Nº de linhas e colunas em "aih500" "procobst.action = 'extract'":
#' c(linhas = nrow(proc.obst(aih500, procobst.action = "extract")),
#'   colunas = ncol(proc.obst(aih500, procobst.action = "extract")))
#' # Quando procobst.action = "identify", nenhum registro é excluído e é
#' # acrescentada uma variável
#' identificar <- proc.obst(aih500, procobst.action = "identify")
#' c(linhas = nrow (identificar), colunas = ncol(identificar))
#' identificar[1:3, c(24,114)]
#' table(identificar$procobst)
#' # Se quiser em inglês :B
#' proc.obst(aih500, procobst.action = "identify", language = "en")$procobst |>
#'  table()
#'
#' @seealso \code{\link{csapAIH}} \code{\link{partos}}
#'
#' @references
#' Brasil. Ministério da Saúde. Secretaria de Atenção à Saúde. Departamento de Regulação, Avaliação e Controle. Coordenação Geral de Sistemas de Informação - 2014. SIH – Sistema de Informação Hospitalar do SUS: Manual Técnico Operacional do Sistema. Ministério da Saúde: Brasília, 2015. 87p.
#'
#' @export
#'
proc.obst <- function(x, procobst.action = "exclude", proc.rea = "PROC_REA", language = "pt")
  {
  if(!is.data.frame(x)) stop("x must be a data frame")
  if(! procobst.action %in% c("exclude", "extract", "identify")) {
    stop("'procobst.action' must be 'exclude', 'extract' or 'identify'")
  }

  # Total of read records
  readrecs = nrow(x)
  if (language == "pt") {
    niveis <- c('sim', 'n\u00E3o')
    suppressWarnings(message("Importados ", format(readrecs, big.mark = "."), " registros."))
  }
  if (language == "en") {
    niveis <- c('yes', 'no')
    message("Read     ", format(readrecs, big.mark = " "), " records.")
  }

#------------------------------------------
#   Obstetric procedures, codes and names
#------------------------------------------
#     0310010012 ASSISTENCIA AO PARTO S/ DISTOCIA
#     0310010020 ATEND AO RECEM-NASCIDO EM SALA DE PARTO
#     0310010039 PARTO NORMAL
#     0310010047 PARTO NORMAL EM GESTACAO DE ALTO RISCO
#     0411010018 DESCOLAMENTO MANUAL DE PLACENTA
#     0411010026 PARTO CESARIANO EM GESTACAO ALTO RISCO
#     0411010034 PARTO CESARIANO
#     0411010042 PARTO CESARIANO C/ LAQUEADURA TUBARIA
#     0411020013 CURETAGEM POS-ABORTAMENTO / PUERPERAL
#     0411020021 EMBRIOTOMIA
  procobst <- c('0310010012', '0310010020', '0310010039', '0310010047', '0411010018',
                '0411010026',  '0411010034', '0411010042', '0411020013', '0411020021')

  nomeproc <- substitute(proc.rea)
  nomeproc <- if(is.character(nomeproc)) nomeproc else deparse(nomeproc)
  proc.rea <- x[[nomeproc]]

  nprocobst <- sum(proc.rea %in% procobst)
  pprocobst <- nprocobst/readrecs
  rpprocobst <- round(pprocobst*100, 1)

  # --------------------------------
  # IF procobst.action == "exclude"
  # --------------------------------
  if (procobst.action == "exclude") {
    x <- x[ ! proc.rea %in% procobst,]
    finrecs = nrow(x)
    pfinrecs <- round(nrow(x)/readrecs*100, 1)

    resumo = rbind(readrecs, nprocobst, finrecs)
    resumo = cbind(resumo, round(c(1, pprocobst, 1-pprocobst)*100,1) )
    colnames(resumo) = c("Freq.", "Perc.")

    if (language == "en") {
      message("Excluded  ", format(nprocobst, big.mark = " "),
              " (", rpprocobst, "\u0025) records for obstetric procedures.")
      message("Exported ",
              formatC(finrecs, big.mark = " "),
              " (", formatC(pfinrecs),
              "\u0025) records.")

      rownames(resumo) = c("Records in the original data frame",
                           "Excluded records for obstetric procedure",
                           "Records in the exported data frame")
    }
    if (language == "pt") {
      suppressWarnings(message("Exclu\u00EDdos   ", format(nprocobst, big.mark = "."),
                               " (", rpprocobst,
                               "\u0025) registros de procedimentos obst\u00E9tricos."))
      suppressWarnings(message("Exportados ",
                               formatC(finrecs, big.mark = "."),
                               " (", formatC(pfinrecs),
                               "\u0025) registros."))

    rownames(resumo) = c("Registros no banco original",
                         "Registros de procedimentos obst\u00E9tricos exclu\u00EDdos",
                         "Registros no banco final exportado")
    }
  }

  # --------------------------------
  # IF procobst.action == "extract"
  # --------------------------------
  if (procobst.action == "extract") {
    x <- x[proc.rea %in% procobst,]
    finrecs = nrow(x)
    pfinrecs <- round(nrow(x)/readrecs*100, 1)

    resumo = rbind("Records in the original data frame" = readrecs,
                   "Extracted records for obstetric procedure" = nprocobst,
                   "Records in the exported data frame" = finrecs)
    resumo = cbind(resumo, round(c(1, pprocobst, pprocobst)*100,1) )
    colnames(resumo) = c("Freq.", "Perc.")

    if (language == "en") {
      message("Extracted ",
              format(nprocobst, big.mark = " "),
              " (", rpprocobst, "\u0025) records for obstetric procedures")
      rownames(resumo) = c("Records in the original data frame",
                           "Extracted records for obstetric procedure",
                           "Records in the exported data frame")
    }

    if (language == "pt") {
      suppressWarnings(message("Exportados  ",
                               formatC(finrecs, big.mark = "."),
                               " (", formatC(pfinrecs),
                               "\u0025) registros de procedimentos obst\u00E9tricos.")
                       )

      rownames(resumo) = c("Registros no banco original",
                           "Registros de procedimentos obst\u00E9tricos exclu\u00EDdos",
                           "Registros no banco final exportado")
    }
  }

  # ---------------------------------
  # IF procobst.action == "identify"
  # ---------------------------------
  if (procobst.action == "identify") {
    x$procobst <- factor(ifelse(proc.rea %in% procobst, 1, 2), labels=niveis)
    finrecs = nrow(x)
    resumo = rbind(readrecs, finrecs)
    colnames(resumo) = "Freq."
    if (language == "pt") {
      rownames(resumo) = c("Registros no banco original",
                           "Registros no banco final")
    }
    if (language == "en") {
      rownames(resumo) = c("Records in the original data frame",
                           "Records in the final data frame")
    }
  }

# Returned object
#----------------------------------------------
  # attributes(x)$resumo <- resumo
  attr(x, which = "resumo") = resumo
  attributes(x)$.internal.selfref <- NULL
  return(x)
}
