# Prepareringsskript for mlt_kutt_2025.
#
# Kilde: Navs aapne statistikk over tiltaksdeltakere (TILT-filene paa nav.no),
# lastet ned 2026-12-04 og renset i firms:
#   ~/Documents/firms/code/R/2026-12-04_02_open_data_build.R
# Derfra leses to filer: fylke x maaned og kommune x maaned.
#
# Tabellen gir fallet i midlertidig loennstilskudd (MLT) fra mai til desember
# 2025 for Navs 12 fylkesenheter. Aapne data foelger de 15 fylkene fra 2024.
# Ni enheter er ett fylke, to er summen av to fylker. Akershus deles paa
# kommune: Baerum, Asker og Jevnaker til Vest-Viken, Lunner til Innlandet
# (Nav Hadeland), resten til Oest-Viken. Inndelingen er Navs enhetsliste
# (Arena-kodefil 2026-12-03).
#
# Celler under 4 er undertrykt i kommunefilene. Resten mellom fylkestallet og
# summen av de kjente kommunene fordeles likt paa de undertrykte kommunene.
#
# Kun base R. Kjoeres fra pakkens rot.

path_fylke   <- "../firms/data/open/clean/county_month.csv"
path_kommune <- "../firms/data/open/clean/municipality_month.csv"

mnd <- as.Date(c("2024-05-01", "2024-12-01", "2025-05-01", "2025-12-01"))
kol <- c("mlt_mai_2024", "mlt_des_2024", "mlt_mai_2025", "mlt_des_2025")

# 1. Fylke --------------------------------------------------------------------

f <- read.csv(path_fylke, encoding = "UTF-8", stringsAsFactors = FALSE)
f$month <- as.Date(f$month)
f <- f[f$month %in% mnd, c("county", "month", "mlt")]

fylke <- reshape(f, idvar = "county", timevar = "month", direction = "wide")
names(fylke) <- c("fylke", kol[match(sub("^mlt\\.", "", names(fylke)[-1]), as.character(mnd))])
stopifnot(nrow(fylke) == 15, !anyNA(fylke))

# 2. Akershus per kommune, 2025 -----------------------------------------------

k <- read.csv(path_kommune, encoding = "UTF-8", stringsAsFactors = FALSE,
              colClasses = c(mun_id = "character"))
k$month <- as.Date(k$month)
k <- k[k$county == "Akershus" & k$month %in% mnd[3:4], c("mun_name", "month", "mlt")]
stopifnot(nrow(k) == 2 * 21)

# Undertrykte celler: fylkestallet minus kjente kommuner, delt likt
n_undertrykt <- 0
for (m in as.character(mnd[3:4])) {
    rad    <- k$month == m
    total  <- fylke[fylke$fylke == "Akershus", kol[match(m, as.character(mnd))]]
    mangler <- rad & is.na(k$mlt)
    rest   <- total - sum(k$mlt[rad], na.rm = TRUE)
    stopifnot(rest >= 0, rest <= 3 * sum(mangler))
    k$mlt[mangler] <- rest / sum(mangler)
    n_undertrykt   <- n_undertrykt + sum(mangler)
}

k$nav_fylke <- "Nav Øst-Viken"
k$nav_fylke[k$mun_name %in% c("Bærum", "Asker", "Jevnaker")] <- "Nav Vest-Viken"
k$nav_fylke[k$mun_name == "Lunner"] <- "Nav Innlandet"
stopifnot(sum(k$nav_fylke == "Nav Vest-Viken") == 6, sum(k$nav_fylke == "Nav Innlandet") == 2)

akershus <- aggregate(mlt ~ nav_fylke + month, data = k, FUN = sum)

# 3. Navs fylkesenheter -------------------------------------------------------

enhet <- data.frame(
    nav_fylke_kode = c("02", "03", "04", "06", "08", "10", "11", "12", "15", "18", "19", "57"),
    nav_fylke      = c("Nav Øst-Viken", "Nav Oslo", "Nav Innlandet", "Nav Vest-Viken",
                       "Nav Vestfold og Telemark", "Nav Agder", "Nav Rogaland", "Nav Vestland",
                       "Nav Møre og Romsdal", "Nav Nordland", "Nav Troms og Finnmark", "Nav Trøndelag"),
    fylker         = c("Østfold, Akershus (del)", "Oslo", "Innlandet, Akershus (Lunner)",
                       "Buskerud, Akershus (del)", "Vestfold, Telemark", "Agder", "Rogaland", "Vestland",
                       "Møre og Romsdal", "Nordland", "Troms, Finnmark", "Trøndelag"),
    stringsAsFactors = FALSE
)

hele <- list(
    "02" = "Østfold", "03" = "Oslo", "04" = "Innlandet", "06" = "Buskerud",
    "08" = c("Vestfold", "Telemark"), "10" = "Agder", "11" = "Rogaland", "12" = "Vestland",
    "15" = "Møre og Romsdal", "18" = "Nordland", "19" = c("Troms", "Finnmark"), "57" = "Trøndelag"
)

for (v in kol) {
    enhet[[v]] <- vapply(hele[enhet$nav_fylke_kode], \(x) sum(fylke[[v]][fylke$fylke %in% x]), numeric(1))
}

# Akershus-delen legges til for 2025. For 2024 finnes ikke kommunetall.
delt <- enhet$nav_fylke %in% akershus$nav_fylke
for (i in which(delt)) {
    a <- akershus[akershus$nav_fylke == enhet$nav_fylke[i], ]
    enhet$mlt_mai_2025[i] <- enhet$mlt_mai_2025[i] + a$mlt[a$month == mnd[3]]
    enhet$mlt_des_2025[i] <- enhet$mlt_des_2025[i] + a$mlt[a$month == mnd[4]]
}
enhet$mlt_mai_2024[delt] <- NA
enhet$mlt_des_2024[delt] <- NA

enhet$mlt_mai_2025 <- round(enhet$mlt_mai_2025)
enhet$mlt_des_2025 <- round(enhet$mlt_des_2025)

enhet$kutt_pst      <- round(100 * (1 - enhet$mlt_des_2025 / enhet$mlt_mai_2025), 1)
enhet$fall_pst_2024 <- round(100 * (1 - enhet$mlt_des_2024 / enhet$mlt_mai_2024), 1)
enhet$anslag        <- enhet$nav_fylke %in% c("Nav Øst-Viken", "Nav Vest-Viken")

mlt_kutt_2025 <- enhet[order(enhet$kutt_pst),
                       c("nav_fylke_kode", "nav_fylke", "fylker", "mlt_mai_2025", "mlt_des_2025",
                         "kutt_pst", "mlt_mai_2024", "mlt_des_2024", "fall_pst_2024", "anslag")]
rownames(mlt_kutt_2025) <- NULL

# 4. Kontroll og lagring ------------------------------------------------------

stopifnot(
    nrow(mlt_kutt_2025) == 12,
    !anyDuplicated(mlt_kutt_2025$nav_fylke_kode),
    abs(sum(mlt_kutt_2025$mlt_mai_2025) - sum(fylke$mlt_mai_2025)) <= 1,
    abs(sum(mlt_kutt_2025$mlt_des_2025) - sum(fylke$mlt_des_2025)) <= 1,
    n_undertrykt == 9
)

print(mlt_kutt_2025)

save(mlt_kutt_2025, file = "data/mlt_kutt_2025.rda", compress = "bzip2")
