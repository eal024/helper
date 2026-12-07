#' The 2025 cut in midlertidig lønnstilskudd, by Nav county unit
#'
#' @encoding UTF-8
#'
#' @description
#' The fall in the number of participants on midlertidig lønnstilskudd (MLT,
#' temporary wage subsidy) from May to December 2025, for Nav's 12 county
#' units. Built from Nav's open statistics. One row per county unit, sorted
#' from the smallest to the largest cut.
#'
#' **A draft, not a finished treatment variable.** Read the section on
#' limitations before using `kutt_pst` as a dose.
#'
#' @section From 15 counties to 12 county units:
#' The open statistics follow the 15 counties of the 2024 division. Nav's
#' register data (Arena) follow Nav's own 12 county units. Nine units are one
#' county. Nav Vestfold og Telemark and Nav Troms og Finnmark are the sum of
#' two counties. Akershus is split by municipality, after Nav's unit list:
#' Bærum, Asker and Jevnaker go to Nav Vest-Viken, Lunner to Nav Innlandet
#' (Nav Hadeland), and the other 17 municipalities to Nav Øst-Viken.
#'
#' Municipality cells below 4 are suppressed in the open statistics. In
#' December 2025 this holds for nine municipalities in Akershus, with 13
#' participants between them. These are spread evenly over the nine. Only
#' Jevnaker of them lies outside Nav Øst-Viken, so the December figures for
#' Nav Øst-Viken and Nav Vest-Viken can be off by one or two persons. The two
#' rows are marked with `anslag`.
#'
#' @section Limitations:
#' - **A realised fall, not a rule.** `kutt_pst` is what happened to the stock
#'   of participants. It is itself an outcome of the cut, not the rule or the
#'   budget that caused it.
#' - **The season is not taken out.** `fall_pst_2024` gives the change over the
#'   same months the year before. Nordland fell by 20 per cent in 2024 and 18
#'   per cent in 2025, so its figure for 2025 may hold no cut at all. Most
#'   other units grew from May to December 2024.
#' - **The cut follows the growth before it.** The units that grew the most up
#'   to May 2025 were cut the most.
#' - **2024 is missing for three units.** The open statistics have MLT by
#'   municipality from 2025 only, so the Akershus split cannot be made for
#'   2024.
#' - **Geography.** It is not checked whether the open statistics place a
#'   participant by residence or by Nav office. Arena places by office.
#' - **End points.** May and December 2025 are one choice of months: the last
#'   month before the cut and the lowest national level.
#'
#' @section Joining with register data:
#' The key is `nav_fylke_kode`, the code of the county unit in Nav's unit
#' table (two digits, stored as text with a leading zero). Check the type of
#' the key in the register data before the join.
#'
#' @format A `data.frame` with 12 rows and 10 columns:
#' \describe{
#'   \item{nav_fylke_kode}{`character`. Code of Nav's county unit (`"02"`–`"57"`).}
#'   \item{nav_fylke}{`character`. Name of the county unit.}
#'   \item{fylker}{`character`. The 2024 counties the unit is built from.}
#'   \item{mlt_mai_2025}{`numeric`. MLT participants in May 2025.}
#'   \item{mlt_des_2025}{`numeric`. MLT participants in December 2025.}
#'   \item{kutt_pst}{`numeric`. Fall from May to December 2025, per cent.}
#'   \item{mlt_mai_2024}{`numeric`. MLT participants in May 2024. `NA` for the three units with a part of Akershus.}
#'   \item{mlt_des_2024}{`numeric`. MLT participants in December 2024. `NA` as above.}
#'   \item{fall_pst_2024}{`numeric`. Fall from May to December 2024, per cent. Negative means growth. `NA` as above.}
#'   \item{anslag}{`logical`. `TRUE` where the December 2025 figure rests on suppressed cells.}
#' }
#'
#' @source Nav's open statistics on programme participants (the TILT files on
#' <https://www.nav.no>), downloaded 2026-12-04. The division into county
#' units is from Nav's unit list in the Arena code file of 2026-12-03.
#' Prepared in `data-raw/prep_mlt_kutt_2025.R`.
#'
#' @examples
#' # The cut per county unit, smallest first
#' mlt_kutt_2025[, c("nav_fylke", "mlt_mai_2025", "mlt_des_2025", "kutt_pst")]
#'
#' # Look up the cut for a county code from register data
#' kode <- c("03", "18", "02")
#' mlt_kutt_2025$kutt_pst[match(kode, mlt_kutt_2025$nav_fylke_kode)]
#'
#' # The cut in 2025 set against the same months in 2024
#' with(mlt_kutt_2025, kutt_pst - fall_pst_2024)
"mlt_kutt_2025"
