# Ler os arquivos da AIH.

Lê os "arquivos reduzidos" da Autorização de Internação Hospitalar
(AIH).

## Usage

``` r
leraih(
  x,
  arquivo = TRUE,
  sep = ",",
  procobst.rm = FALSE,
  parto.rm = FALSE,
  longa.rm = FALSE,
  cep = NULL,
  cnes = NULL,
  vars = NULL,
  ...
)
```

## Arguments

- x:

  Alvo da função. Banco de dados com a estrutura dos arquivos da AIH,
  carregado como `data frame` na seção de trabalho ou armazenado em
  arquivo em formato dbc, dbf ou csv.

- arquivo:

  x é um arquivo de dados? Padrão é `TRUE`.

- sep:

  usado para a leitura de arquivos da AIH em formato CSV; pode ser ";"
  para arquivos separados por ponto-e-vírgula e com vírgula como
  separador decimal, ou "," para arquivos separados por vírgula e com
  ponto como separador decimal.

- procobst.rm:

  As internações para procedimentos obstétricos devem ser excluídas?
  Padrão é `TRUE`. v. details.

- parto.rm:

  `TRUE` (padrão) exclui as internações por parto (`v. detalhes`);

- longa.rm:

  As internações de longa permanência (tipo 5) devem ser excluídas?
  Padrão é `TRUE`. v. details.

- cep:

  argumento lógico; `TRUE` (padrão) inclui no banco o Código de
  Endereçamento Postal do indivíduo.

- cnes:

  argumento lógico; `TRUE` (padrão) inclui no banco o nº do hospital no
  Cadastro Nacional de Estabelecimentos de Saúde.

- vars:

  Variáveis da AIH para seleção. O padrão (`vars = NULL`), seleciona o
  conjunto usado em
  [`csapAIH`](https://fulvionedel.github.io/csapAIH/reference/csapAIH.md). v.
  details.

- ...:

  outros parâmetros das funções utilizadas para a leitura de arquivos.

## Details

- x pode ser:

  1.  um arquivo de dados (RD\*) armazenado num diretório;

  2.  um banco de dados presente como objeto no espaço de trabalho do R,
      com a estrutura dos arquivos da AIH e pelo menos com as variáveis
      da "lista mínima" do argumento `vars`.

  Se for um arquivo, o nome deve ser escrito entre aspas e com a
  extensão do arquivo (DBC, DBF ou CSV, em minúsculas ou maiúsculas). Se
  não estiver no diretório de trabalho ativo, seu nome deve ser
  precedido pelo caminho (path) até o diretório de armazenamento. Se
  estiver em outro formato, podem-se usar os argumentos da função
  [`read.table`](https://rdrr.io/r/utils/read.table.html) para tentar a
  leitura dos dados.

- `procbst.rm` TRUE (padrão) exclui as internações por procedimentos
  relacionados ao parto ou abortamento. São excluídas as internações
  pelos seguintes procedimentos obstétricos registrados na variável
  `PROC_REA`, independente do diagnóstico principal de internação:

  - 0310010012 ASSISTENCIA AO PARTO S/ DISTOCIA

  - 0310010020 ATENDIMENTO AO RECÉM-NASCIDO EM SALA DE PARTO

  - 0310010039 PARTO NORMAL

  - 0310010047 PARTO NORMAL EM GESTAÇÃO DE ALTO RISCO

  - 0411010018 DESCOLAMENTO MANUAL DE PLACENTA

  - 0411010026 PARTO CESARIANO EM GESTAÇÃO ALTO RISCO

  - 0411010034 PARTO CESARIANO

  - 0411010042 PARTO CESARIANO C/ LAQUEADURA TUBÁRIA

  - 0411020013 CURETAGEM PÓS-ABORTAMENTO / PUERPERAL

  - 0411020021 EMBRIOTOMIA

- `parto.rm ` TRUE (padrão) exclui as internações por parto pelo campo
  diagnóstico (variável `DIAG_PRINC`), independente do procedimento. São
  excluídas as internações com os seguintes diagnósticos (CID-10):

  - O80 Parto único espontâneo

  - O81 Parto único por fórceps ou vácuo-extrator

  - O82 Parto único por cesariana

  - O83 Outros tipos de parto único assistido

  - O84 Parto múltiplo

- `longa.rm ` TRUE (padrão) exclui as internações de "longa permanência"
  (Tipo 5).

É retornada uma mensagem informando o número de registros lidos, o
número e proporção de registros excluídos e o total de registros
importados.

## See also

[`read.table`](https://rdrr.io/r/utils/read.table.html),
[`read.csv`](https://rdrr.io/r/utils/read.table.html),
[`read.dbc`](https://rdrr.io/pkg/read.dbc/man/read.dbc.html),
[`proc.obst`](https://fulvionedel.github.io/csapAIH/reference/proc.obst.md)
[`partos`](https://fulvionedel.github.io/csapAIH/reference/partos.md)

## Examples

``` r
leraih(aih500) |> head(2)
#> Importados 500 registros.
#> Gravados 500 (100,0%) registros.
#>            n.aih munres munint data.inter data.saida   sexo       nasc    cid
#>           <fctr> <fctr> <fctr>     <Date>     <Date> <fctr>     <Date> <char>
#> 1: 4317109123778 430720 430700 2017-12-21 2017-12-28    fem 1938-01-27   N189
#> 2: 4318100708361 432145 432145 2018-01-18 2018-01-20    fem 1990-11-10   O689
#>    idade
#>    <num>
#> 1:    79
#> 2:    27
leraih(aih500, procobst.rm = TRUE) |> head(2)
#> Importados 500 registros.
#> Excluídos 61  (12,2%) registros de partos e outros procedimentos obstétricos.
#> Gravados 439 (87,8%) registros.
#>            n.aih munres munint data.inter data.saida   sexo       nasc    cid
#>           <fctr> <fctr> <fctr>     <Date>     <Date> <fctr>     <Date> <char>
#> 1: 4317109123778 430720 430700 2017-12-21 2017-12-28    fem 1938-01-27   N189
#> 2: 4317107038640 432000 432000 2017-12-22 2017-12-23    fem 1971-10-20   S423
#>    idade
#>    <num>
#> 1:    79
#> 2:    46
leraih(aih500, parto.rm = TRUE) |> head(2)
#> Importados 500 registros.
#> Excluídos 41  (8,2%) registros com CID de parto.
#> Gravados 459 (91,8%) registros.
#>            n.aih munres munint data.inter data.saida   sexo       nasc    cid
#>           <fctr> <fctr> <fctr>     <Date>     <Date> <fctr>     <Date> <char>
#> 1: 4317109123778 430720 430700 2017-12-21 2017-12-28    fem 1938-01-27   N189
#> 2: 4318100708361 432145 432145 2018-01-18 2018-01-20    fem 1990-11-10   O689
#>    idade
#>    <num>
#> 1:    79
#> 2:    27
leraih(aih500, vars = "RACA_COR") |> head(2)
#> Importados 500 registros.
#> Gravados 500 (100,0%) registros.
#>    munres data.inter   sexo    cid raca_cor idade
#>    <fctr>     <Date> <fctr> <char>   <fctr> <num>
#> 1: 430720 2017-12-21    fem   N189       01    79
#> 2: 432145 2018-01-18    fem   O689       01    27
leraih(aih500, vars = "pessoa") |> head(2)
#> Importados 500 registros.
#> Gravados 500 (100,0%) registros.
#>            n.aih munres munint data.inter data.saida   sexo       nasc    cid
#>           <fctr> <fctr> <fctr>     <Date>     <Date> <fctr>     <Date> <char>
#> 1: 4317109123778 430720 430700 2017-12-21 2017-12-28    fem 1938-01-27   N189
#> 2: 4318100708361 432145 432145 2018-01-18 2018-01-20    fem 1990-11-10   O689
#>    instru raca_cor  etnia idade
#>    <fctr>   <fctr> <fctr> <num>
#> 1:      0       01   0000    79
#> 2:      0       01   0000    27
leraih(aih500, vars = "custo") |> head(2)
#> Importados 500 registros.
#> Gravados 500 (100,0%) registros.
#>            n.aih munres munint data.inter data.saida   sexo       nasc    cid
#>           <fctr> <fctr> <fctr>     <Date>     <Date> <fctr>     <Date> <char>
#> 1: 4317109123778 430720 430700 2017-12-21 2017-12-28    fem 1938-01-27   N189
#> 2: 4318100708361 432145 432145 2018-01-18 2018-01-20    fem 1990-11-10   O689
#>    VAL_SH VAL_SP VAL_SADT VAL_RN VAL_ACOMP VAL_ORTP VAL_SANGUE VAL_SADTSR
#>     <num>  <num>    <num>  <num>     <num>    <num>      <num>      <num>
#> 1: 538.38  68.72        0      0         0        0          0          0
#> 2: 521.48 276.43        0      0         0        0          0          0
#>    VAL_TRANSP VAL_OBSANG VAL_PED1AC VAL_TOT VAL_UTI VAL_SH_FED VAL_SP_FED
#>         <num>      <num>      <num>   <num>   <num>      <num>      <num>
#> 1:          0          0          0  607.10       0          0          0
#> 2:          0          0          0  797.91       0          0          0
#>    VAL_SH_GES VAL_SP_GES VAL_UCI idade
#>         <num>      <num>   <num> <num>
#> 1:          0          0       0    79
#> 2:          0          0       0    27
if (FALSE) { # \dontrun{
leraih("data-raw/RDRS1801.csv") |> head(2)
leraih("data-raw/RDRS1801.dbc") |> head(2)
leraih("data-raw/RDRS1801.dbf") |> head(2)
leraih("data-raw/RDRS1801.dbc", procobst.rm = TRUE) |> head(2)
leraih("data-raw/RDRS1801.dbc", cep = TRUE) |> head(2)
} # }
```
