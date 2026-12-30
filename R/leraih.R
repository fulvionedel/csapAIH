#' @title Ler os arquivos da AIH.
#' @aliases leraih
#'
#' @description Lê os "arquivos reduzidos" da Autorização de Internação Hospitalar (AIH).
#' @param x Alvo da função. Banco de dados com a estrutura dos arquivos da AIH, carregado como \code{data frame} na seção de trabalho ou armazenado em arquivo em formato dbc, dbf ou csv.
#' @param arquivo x é um arquivo de dados? Padrão é \code{TRUE}.
#' @param sep usado para a leitura de arquivos da AIH em formato CSV; pode ser ";" para arquivos separados por ponto-e-vírgula e com vírgula como separador decimal, ou "," para arquivos separados por vírgula e com ponto como separador decimal.
#' @param procobst.rm As internações para procedimentos obstétricos devem ser excluídas? Padrão é \code{TRUE}. v. details.
#' @param parto.rm \code{TRUE} (padrão) exclui as internações por parto (\code{v. detalhes});
#' @param longa.rm As internações de longa permanência (tipo 5) devem ser excluídas? Padrão é \code{TRUE}. v. details.
#' @param cep argumento lógico; \code{TRUE} (padrão) inclui no banco o Código de Endereçamento Postal do indivíduo.
#' @param cnes argumento lógico; \code{TRUE} (padrão) inclui no banco o nº do hospital no Cadastro Nacional de Estabelecimentos de Saúde.
#' @param vars Variáveis da AIH para seleção. O padrão (\code{vars = NULL}), seleciona o conjunto usado em \code{\link{csapAIH}}. v. details.
#' @param ... outros parâmetros das funções utilizadas para a leitura de arquivos.
#'
#' @details
#'  \itemize{
#'   \item x pode ser:
#'    \enumerate{
#'     \item um arquivo de dados (RD*) armazenado num diretório;
#'     \item um banco de dados presente como objeto no espaço de trabalho do R, com a estrutura dos arquivos da AIH e pelo menos com as variáveis da "lista mínima" do argumento \code{vars}.
#'    }
#' Se for um arquivo, o nome deve ser escrito entre aspas e com a extensão do arquivo (DBC, DBF ou CSV, em minúsculas ou maiúsculas). Se não estiver no diretório de trabalho ativo, seu nome deve ser precedido pelo caminho (path) até o diretório de armazenamento. Se estiver em outro formato, podem-se usar os argumentos da função \code{\link{read.table}} para tentar a leitura dos dados.
#'
#' \item \code{procbst.rm} TRUE (padrão) exclui as internações por procedimentos relacionados ao parto ou abortamento. São excluídas as internações pelos seguintes procedimentos obstétricos registrados na variável \code{PROC_REA}, independente do diagnóstico principal de internação:
#'   \itemize{
#'    \item 0310010012  ASSISTENCIA AO PARTO S/ DISTOCIA
#'    \item 0310010020  ATENDIMENTO AO RECÉM-NASCIDO EM SALA DE PARTO
#'    \item 0310010039  PARTO NORMAL
#'    \item 0310010047  PARTO NORMAL EM GESTAÇÃO DE ALTO RISCO
#'    \item 0411010018  DESCOLAMENTO MANUAL DE PLACENTA
#'    \item 0411010026  PARTO CESARIANO EM GESTAÇÃO ALTO RISCO
#'    \item 0411010034  PARTO CESARIANO
#'    \item 0411010042  PARTO CESARIANO C/ LAQUEADURA TUBÁRIA
#'    \item 0411020013  CURETAGEM PÓS-ABORTAMENTO / PUERPERAL
#'    \item 0411020021  EMBRIOTOMIA
#'    }
#' \item \code{parto.rm } TRUE (padrão) exclui as internações por parto pelo campo diagnóstico (variável \code{DIAG_PRINC}), independente do procedimento. São excluídas as internações com os seguintes diagnósticos (CID-10):
#'  \itemize{
#'   \item O80 Parto único espontâneo
#'   \item O81 Parto único por fórceps ou vácuo-extrator
#'   \item O82 Parto único por cesariana
#'   \item O83 Outros tipos de parto único assistido
#'   \item O84 Parto múltiplo
#'  }
#' \item \code{longa.rm } TRUE (padrão) exclui as internações de "longa permanência" (Tipo 5).
#' }
#' É retornada uma mensagem informando o número de registros lidos, o número e proporção de registros excluídos e o total de registros importados.
#'
#'
#' @examples
#' leraih(aih500) |> head(2)
#' leraih(aih500, procobst.rm = TRUE) |> head(2)
#' leraih(aih500, parto.rm = TRUE) |> head(2)
#' leraih(aih500, vars = "RACA_COR") |> head(2)
#' leraih(aih500, vars = "pessoa") |> head(2)
#' leraih(aih500, vars = "custo") |> head(2)
#' \dontrun{
#' leraih("data-raw/RDRS1801.csv") |> head(2)
#' leraih("data-raw/RDRS1801.dbc") |> head(2)
#' leraih("data-raw/RDRS1801.dbf") |> head(2)
#' leraih("data-raw/RDRS1801.dbc", procobst.rm = TRUE) |> head(2)
#' leraih("data-raw/RDRS1801.dbc", cep = TRUE) |> head(2)
#' }
#'
#' @seealso
#'   \code{\link{read.table}}, \code{\link{read.csv}}, \code{\link[read.dbc]{read.dbc}},
#'   \code{\link{proc.obst}} \code{\link{partos}}
#'
#' @importFrom utils hasName
#' @importFrom data.table fread setDT
#' @importFrom dplyr relocate
#'
#' @export
#'
leraih <- function(x, arquivo = TRUE, sep = ",", procobst.rm = FALSE, parto.rm = FALSE, longa.rm = FALSE, cep = NULL, cnes = NULL, vars = NULL, ...) {
  # Define parâmetro 'arquivo' = FALSE se x for um data frame no espaço de trabalho
  if (is.data.frame(x)) {
    arquivo <- FALSE
    aih <- x
    # if(is.tbl(x)) x <- as.data.frame(x)
  } else # Leitura do arquivo de dados    # Lego limae data
    if (isTRUE(arquivo)) {
      if ( isTRUE(grepl('dbc', x, ignore.case = TRUE))) {
        aih <- read.dbc::read.dbc(x, as.is = TRUE, ...)
        } else
          if ( isTRUE(grepl('dbf', x, ignore.case = TRUE) )) {
            aih <- foreign::read.dbf(x, as.is = TRUE, ...)
            } else
              if ( isTRUE(grepl('csv', x, ignore.case=T))) {
                aih <- data.table::fread(x, sep = sep,
                                         colClasses = list(character = c('PROC_REA', 'N_AIH', 'MUNIC_RES', 'MUNIC_MOV', 'CEP', 'CNES', 'DT_INTER', 'DT_SAIDA', 'NASC')), ...)
      } else
      warning('------------------------------------------------------\n
                ERRO DE LEITURA em ', deparse(substitute(x)), ' \n
                O objeto deve ser da um "data.frame" ou um arquivo \n
                no formato .dbc, .dbf ou .csv. \n
                -----------------------------------------------------\n ')
  }
#
  # Total de registros importados
  fr <- nlidos <- nrow(aih)
  message(paste(c("Importados ",
                  suppressWarnings(formatC(nlidos, big.mark = ".")),
                  " registros.")))
  importados <- paste(c("Importados", nlidos, 100, "registros."))

  # Permite a operação com os CIDs
  if(!is.character(aih$DIAG_PRINC)) {
    aih$DIAG_PRINC <- as.character(aih$DIAG_PRINC)
  }

  # Define como data.table
  aih <- setDT(aih)

  #########################################
  # ####  Seleção de registros (exclusão)

  #   Partos e outros procedimentos obstétricos
  # ---------------------------------------------
  if (isTRUE(parto.rm)) {
    aih <- aih[ DIAG_PRINC < "O80" | DIAG_PRINC >= "O85", ]
    # x <- subset(x, subset = x$DIAG_PRINC < "O80" | x$DIAG_PRINC >= "O85")
    fr <- nlidos - nrow(aih)
    pfr <- round(fr / nlidos * 100, 1)
    fr.form <- suppressWarnings(format(fr, big.mark = "."))
    pfr.form <- format(pfr, decimal.mark = ",")
    nrmparto <- fr # nº de partos excluídos
    message("Exclu\u00EDdos ", fr.form, "  (", pfr.form, "\u0025) registros com CID de parto.")
  }
  if(isTRUE(procobst.rm)) {
    temp <- ifelse(isTRUE(parto.rm), "outros ", "partos e outros ")
    tamagora <- nrow(aih)
    aih <- suppressMessages(proc.obst(aih))
    fr <- tamagora - nrow(aih)
    pfr <- round(fr / nlidos * 100, 1)
    fr.form <- suppressWarnings(format(fr, big.mark = "."))
    pfr.form <- format(pfr, decimal.mark = ",")
    #   excluidos.obst <- c("Exclu\u00EDdos",
    #                       fr, pfr,
    #                       "registros de procedimentos obst\u00E9tricos.")
      message( c("Exclu\u00EDdos ",
                 fr.form, "  (", pfr.form, "\u0025) "),
               "registros de ", temp, "procedimentos obst\u00E9tricos." )
    nrmprocobst <- fr #nº proc. obst. excluídos
  }

  #   AIHs de longa permanência
  # ------------------------------
  if(isFALSE(hasName(x, "IDENT"))) {
    longa.rm <- FALSE
  }
  if (isTRUE(longa.rm)) {
    fr <- sum(aih$IDENT == 5, na.rm = TRUE) # Agradeço a [Sidney Bissoli](https://github.com/fulvionedel/csapAIH/issues/17)
    pfr <- round((fr/nlidos)*100,1)
    fr.form <- suppressWarnings(format(fr, big.mark = "."))
    pfr.form <- format(pfr, decimal.mark = ",")
    aih <- aih[IDENT == 1, ]
    message("Exclu\u00EDdos  ", fr.form, "  (", pfr.form, "\u0025) registros de AIH de longa perman\u00EAncia.")
    excluidos.lp <- c("Exclu\u00EDdos", fr, pfr,
                      "registros de AIH de longa perman\u00EAncia.")
    # nrmlp <- nrow(aih) # nº de registros após a remoção das AIHs de longa permanência
    nrmlp <- fr #nº AIH longa permanência excluídas
  }

################################################################################
#   Construção da tabela com o resumo das importações
  temp <- round(nrow(aih)/nlidos*100, 1) |> format(fr, decimal.mark = ",", nsmall = 1)
  message(paste0("Gravados ", nrow(aih)|> format(fr, big.mark = "."), " (", temp, "%) ", "registros.")) |> suppressWarnings()
  objeto <- "Lidos"
  leitura <- nlidos

if(isTRUE(parto.rm)) {
  leitura <- rbind(leitura, nrmparto)
  objeto <- c(objeto, " -partos")
}
if(isTRUE(procobst.rm)) {
  leitura <- rbind(leitura, nrmprocobst)
  objeto <- c(objeto, " -procedimentos obst\u00E9tricos")
}
if(isTRUE(longa.rm)) {
  leitura <- rbind(leitura, nrmlp)
  objeto <- c(objeto, " -AIHs de longa perman\u00EAncia")
}
objeto <- c(objeto, "Gravados")
leitura <- rbind(leitura, nrow(aih))

vezes <- (nrow(leitura))
colnames(leitura) <- "N"
leitura <- cbind(leitura, '%' = leitura[1:vezes]/leitura[[1]]*100) |>
  as.data.frame()
leitura[1,2] <- ""
rownames(leitura) <- objeto

###########################################
  # Seleção de variáveis
  varsmin <- c("MUNIC_RES", "DT_INTER", "SEXO", "IDADE", "COD_IDADE", "DIAG_PRINC")
  lista1 <- c("N_AIH", varsmin[1], "MUNIC_MOV", varsmin[2], "DT_SAIDA", varsmin[3], "NASC", varsmin[4:6])

  if(is.null(vars)) vars <- lista1 else
    if("1" %in% vars) vars <- lista1 else
      if("2" %in% vars) vars <- varsmin else
        if("3" %in% vars) vars <- c(varsmin, "DT_SAIDA", "MUNIC_MOV") else
          if(any(c("pessoa", "p") %in% vars)) {
            vars <- c(lista1, "INSTRU", "RACA_COR", "ETNIA")
          } else
            if(any(c("tempo", "t") %in% vars)) {
              vars <- c(lista1, "QT_DIARIAS", "DIAS_PERM")
            } else
              if(any(c("custo", "c") %in% vars)) {
                vars <- c(lista1, grep("^VAL_", names(aih), value = TRUE))
              } else
                vars <- c(varsmin, vars)

  if(isTRUE(cep))  { vars <- c(vars, "CEP") }
  if(isTRUE(cnes)) { vars <- c(vars, "CNES") }

  'MUNIC_RES' <- 'DT_INTER' <- 'DT_SAIDA' <- 'SEXO' <- 'DIAG_PRINC' <- 'IDENT' <- 'NASC' <- 'munres' <- 'munint' <- NULL

  nomesvar <- c("cep"        = "CEP",
                "cnes"       = "CNES",
                "data.inter" = "DT_INTER",
                "data.saida" = "DT_SAIDA",
                "n.aih"      = "N_AIH",
                "munres"     = "MUNIC_RES",
                "munint"     = "MUNIC_MOV",
                "nasc"       = "NASC",
                "sexo"       = "SEXO",
                "cid"        = "DIAG_PRINC",
                "raca_cor"   = "RACA_COR",
                "instru"     = "INSTRU",
                "etnia"      = "ETNIA")

    #########################################
    # Criar as variáveis do banco final

    vars <- unique(vars) # Pra não duplicar CEP, por exemplo
    aih <- aih[, vars, with = FALSE]
    aih <- aih[, `:=` (DT_INTER = as.Date(DT_INTER, format="%Y%m%d"),
                       idade = csapAIH::idadeSUS(aih)[,"idade"],
                       SEXO = factor(SEXO, levels=c(1,3), labels=c("masc", "fem"))) ]
    if("DT_SAIDA" %in% names(aih)) {
      aih <- aih[, DT_SAIDA := as.Date(DT_SAIDA, , format="%Y%m%d")]
    }
    if("NASC" %in% names(aih)) {
      aih <- aih[, NASC := as.Date(NASC, , format="%Y%m%d")]
    }

    aih <- aih[, !names(aih) %in% c("IDADE", "COD_IDADE", "IDENT"), with = FALSE]
    # cid <- aih$DIAG_PRINC


  # ###########################
  # ### Montar o objeto final #
  # ###########################
    rotulos <- list(n.aih  = "No. da AIH",
                    munres = "Munic\u00EDpio de resid\u00EAncia",
                    munint = "Munic\u00EDpio de interna\u00E7\u00E3o",
                    sexo   = "Sexo",
                    nasc   = "Data de nascimento",
                    idade  = "Idade",
                    csap   = "CSAP",
                    grupo  = "Grupo de causa CSAP",
                    cid    = "CID-10",
                    data.inter = "Data de interna\u00E7\u00E3o",
                    data.saida = "Data de sa\u00EDda")
    aih <- aih |>
      dplyr::rename(dplyr::any_of(nomesvar))

    for(i in names(rotulos)) {
      if(i %in% names(aih)) {
        data.table::setattr(aih[[i]], "label", rotulos[[i]])
      }
    }

  if("cep" %in% names(aih)) {
    aih <- aih |>
      relocate(cep, .after = munres)
  #   # Hmisc::label(banco$cep) <- 'C\u00F3digo de Endere\u00E7amento Postal'
  #   # attr(X$cep, which = "label") <- "Codigo de Enderecamento Postal"
  }
  if("cnes" %in% names(aih)) {
    if("munint" %in% names(aih)) {
      aih <- aih |>
        relocate(cnes, .after = munint)
    } else
      if("cep" %in% names(aih)) {
        aih <- aih |>
          relocate(cnes, .after = cep)
      } else {
        aih <- aih |>
          relocate(cnes, .after = munres)
      }
  #   # Hmisc::label(banco$cnes) <- 'N\u00B0 do hospital no CNES'
  #   # attr(x$cnes, which = "label") <- "No. do hospital no CNES"
  }

  # attr(aih, which = "resumo") <- leitura
  attributes(aih)$resumo <- leitura
  return(aih)

    # cid = as.character(x$DIAG_PRINC)
    #
    # attr(x$n.aih, which = "label") <- "No. da AIH"
    # attr(x$munres, which = "label") <- "Municipio de residencia"
    # attr(x$munint, which = "label") <- "Municipio de internacao"
    # attr(x$sexo, which = "label") <- "Sexo"
    # attr(x$nasc, which = "label") <- "Data de nascimento"
    # attr(x$idade, which = "label") <- "Idade"
    # attr(x$fxetar.det, which = "label") <- "Faixa etaria detalhada"
    # attr(x$fxetar5, which = "label") <- "Faixa etaria quinquenal"
    # attr(x$cid, which = "label") <- "CID-10"
    # x$cid <- as.character(banco$cid)
    # attr(x$proc.rea, which = "label") <- "Procedimento realizado"
    # attr(x$data.inter, which = "label") <- "Data de internacao"
    # attr(x$data.saida, which = "label") <- "Data de saida"
    #
  return(x)
}
