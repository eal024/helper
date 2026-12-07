# helper

En R-pakke med hjelpefunksjoner og datasett for norsk statistikkarbeid.

## Installasjon

```r
# Installer fra GitHub (krever devtools)
devtools::install_github("eal024/helper")

# Eller installer lokalt fra kildekoden
devtools::install()
```

## Datasett

### `grunnbelop_long`

Månedlig tidsserie for grunnbeløpet i folketrygden (G), basert på NAVs publiserte tabell over historiske G-verdier.

```r
library(helper)

# Last inn datasettet
data(grunnbelop_long)

# Se de første radene
head(grunnbelop_long)
```

**Kolonner:**

| Kolonne              | Type  | Beskrivelse                                          |
|----------------------|-------|------------------------------------------------------|
| `periode`            | Date  | Første dag i måneden (YYYY-MM-DD)                   |
| `grunnbelop_per_ar`  | num   | Grunnbeløp i NOK per år for perioden               |
| `grunnbelop_per_maned` | num | Grunnbeløp i NOK per måned for perioden            |
| `gjennomsnitt_per_ar` | num  | Gjennomsnittlig grunnbeløp i NOK per år             |
| `omregnings_faktor`  | num   | Omregningsfaktor ved G-justering                    |

**Kilde:** NAV — [Grunnbeløpet i folketrygden (G)](https://www.nav.no/grunnbelopet)

### `angev98`

Replikasjonsdatasett fra Angrist & Evans (1998), *"Children and Their Parents' Labor Supply: Evidence from Exogenous Variation in Family Size"*, American Economic Review 88(3): 450–477.

Utvalget er trukket fra US Census 1980 (Public Use Micro Sample, 5 %): gifte mødre i alderen 21–35 år med minst to barn (N = 394 840, 49 variabler). Brukes klassisk til IV-estimering av kausaleffekten av fertilitet på kvinners arbeidstilbud.

```r
data(angev98)

# OLS (biased)
lm(workedm ~ morekids, data = angev98)

# IV (manuell 2SLS): samesex som instrument for morekids
fs <- lm(morekids ~ samesex + agem + boy1st + boy2nd, data = angev98)
angev98$morekids_hat <- predict(fs)
lm(workedm ~ morekids_hat + agem + boy1st + boy2nd, data = angev98)
# NB: SE-ene fra second stage er feil ved manuell 2SLS.
```

**Sentrale variabler:**

| Gruppe       | Variabler                                                       |
|--------------|-----------------------------------------------------------------|
| Utfall       | `workedm`, `weeksm`, `hourswm`, `incomem`                       |
| Endogen      | `morekids`, `kidcount`                                          |
| Instrument   | `samesex`, `twins2`, `multi2nd`, `boys2`, `girls2`              |
| Kovariater   | `agem`, `agefstm`, `boy1st`, `boy2nd`, `blackm`, `hispm`, …     |

**Kilde:** Angrist & Evans (1998), [JSTOR 116844](https://www.jstor.org/stable/116844). Originaldata: US Census Bureau, 1980 PUMS 5 %.

### SSB-kodeverk: `nace_hovednaring`, `styrk_yrkeskat`, `styrk_noa`, `sektor_kode`

Fire oppslagstabeller for SSB-kodeverk brukt i Aa-registeret. Alle er *utvidet* — én rad per kode, ikke intervaller — så de kan brukes direkte med `merge()` uten intervall-logikk.

| Datasett | Fra | Til | Rader |
|---|---|---|---|
| `nace_hovednaring` | NACE-SN07, to første sifre | SSBs 15 hovednæringer | 99 |
| `styrk_yrkeskat` | STYRK-08, første siffer | 10 yrkeskategorier | 10 |
| `styrk_noa` | STYRK-08, fire sifre | 47 NOA-grupper (Stami) | 406 |
| `sektor_kode` | Institusjonell sektorkode | OFF/PRIV og STAT/KOMM/PRIV | 6 |

```r
data(nace_hovednaring)

# Femsifret NACE-kode -> hovednaering
koder <- c("47110", "01110", "86101")
nace_hovednaring$hovednaring[match(substr(koder, 1, 2), nace_hovednaring$naring2)]
# [1] "Varehandel; reparasjon av motorvogner"
# [2] "Jordbruk, skogbruk og fiske"
# [3] "Helse- og sosialtjenester"
```

**Tre ting å være klar over:**

- **Ledende null.** Nøklene er `character`. Er næringskoden lagret numerisk, faller den ledende nullen bort, og `substr(kode, 1, 2)` gir `"12"` i stedet for `"01"`. Feilen er stille og rammer alle næringer 01–09. Sjekk `table(nchar(kode))` først.
- **«P»-prefikset.** I Aa-registeret ligger yrkeskoden som `styrk08_kode` med en `"P"` foran — bruk `substr(styrk08_kode, 2, 2)` for første siffer.
- **Tidsgyldighet.** NACE-SN07 gjelder fra 2009, `styrk_noa` kun fra 2014 (STYRK→STYRK-08-bruddet endret siffer 2–4), `sektor_kode` kun fra 2015.

`sektor_kode` inneholder bare de offentlige kodene — bruk `merge(all.x = TRUE)` og sett `NA` til `"PRIV"`.

**Kilde:** [NACE-SN07](https://www.ssb.no/virksomheter-foretak-og-regnskap/nace), [STYRK-08](https://www.ssb.no/arbeid-og-lonn/artikler-og-publikasjoner/standard-for-yrkesklassifisering-styrk-08), [SSB Klass 39](https://www.ssb.no/klass/klassifikasjoner/39). Grupperingene er hentet fra Navs SAS-program mot Aa-registeret.

### Nav-kontor: `nav_kontor`, `nav_enheter`, `nav_mottak`

Nav sine lokalkontor slik nav.no lister dem (NORG-record per kontorside), med NORG-enhetsnummer, orgnr, adresse, kommune og publikumsmottak. Øyeblikksbilde per 2026-09-24 — ingen historikk.

| Datasett | Innhold | Rader |
|---|---|---|
| `nav_kontor` | Lokalkontor (`type == "LOKAL"`), én rad per kontor, nøkkel `enhet_nr` | 243 |
| `nav_enheter` | Alle enheter nav.no lister, inkl. hjelpemiddelsentraler og enheter uten publikumsmottak | 261 |
| `nav_mottak` | Publikumsmottak med besøksadresse og åpningstider, én rad per mottak | 365 |

```r
data(nav_kontor)

# Kommune for en Arena-kontorkode
nav_kontor$kommune[match("0328", nav_kontor$enhet_nr)]
# [1] "OSLO"

# Kontor med drop-in (minst én ukedag uten timeavtale)
table(nav_kontor$dropin)
```

**Tre ting å være klar over:**

- **`enhet_nr`** er NORG-koden (fire sifre, gammelt fylkesprefiks). Antatt lik Arenas kontorkode — ikke bekreftet mot registerdata ennå.
- **Kommunenummer** følger 2024-inndelingen. Fra Brreg for 235 kontor, fra postnummer for 8 (`kommunenr_kilde`).
- **Koordinater.** `lat`/`lon` fra Kartverkets adresse-API på beliggenhetsadressen (kontor) og besøksadressen (mottak). Rett i `plot(lon, lat, asp = 2)` eller ggplot2 med `coord_quickmap()`.
- **Besøkskontor vs. arbeidsplass.** Alle 243 lokalkontor har minst ett publikumsmottak; 50 har flere (opptil seks), se `nav_mottak`. Enhetene uten mottak i `nav_enheter` (økonomi, kontroll, utland) er rene arbeidsplasser.

**Kilde:** nav.no kontorsider, [Enhetsregisteret](https://data.brreg.no/enhetsregisteret/api/dokumentasjon/no/index.html), Brings postnummerregister. Henting og kobling i `phd-data/nav_kontor/`, prep i `data-raw/prep_nav_kontor.R`.

### Dagligvarebutikker: `dagligvare`

Alle fysiske dagligvarebutikker i Norge som underenheter i Enhetsregisteret (NACE 47.110), med kjede, eierforetak, adresse, kommune og koordinater fra Kartverket. Øyeblikksbilde per 2026-09-24 — ingen historikk, ingen nedlagte butikker.

| Datasett | Innhold | Rader |
|---|---|---|
| `dagligvare` | Én rad per butikk, nøkkel `orgnr` | 6 194 |

```r
data(dagligvare)

# Butikker per gruppe
sort(table(dagligvare$gruppe), decreasing = TRUE)

# Bare dagligvare (ikke kiosk) med gatenøyaktig koordinat
d <- dagligvare[!dagligvare$kiosk & substr(dagligvare$geo_kvalitet, 1, 1) %in% c("A", "B"), ]
```

**Tre ting å være klar over:**

- **Kjeden leses av butikknavnet**, ikke av eieren: franchisekjeder (REMA 1000, Kiwi) har ett eierselskap per butikk. `kjede` er `NA` for 2 682 uavhengige butikker.
- **Kiosker** (Narvesen, 7-Eleven, Mix) deler næringskoden og er med, flagget med `kiosk`.
- **`geo_kvalitet`** sier hvordan koordinaten ble funnet: `A_*` gatenøyaktig (88 %), `B_fuzzy`, `C_postnr` (postnummer-sentroide), `D_ingen`. Se `?dagligvare`.

**Kobling mot registerdata (S):** nøkkelen er `orgnr` = virksomhetsnummer. `bedrift_org_nr` i Navs person-virksomhet-register er virksomhetsnummer (sjekket på S 2026-09-25), `aa_inntekt_kol` har `virksomhet_nr`. Konverter til `character`, left-join *fra* `dagligvare` slik at butikker uten deltakere blir null. Se `?dagligvare`, avsnittet «Joining with register data». For `nav_kontor` er nøkkelen `enhet_nr` (behold ledende null), se `?nav_kontor`.

**Kilde:** [Enhetsregisteret](https://data.brreg.no/enhetsregisteret/api/dokumentasjon/no/index.html) (NLOD), [Kartverkets adresse-API](https://ws.geonorge.no/adresser/v1) (CC BY 4.0). Uttrekk og geokoding i `phd-data/butikker/`, prep i `data-raw/prep_dagligvare.R`.

### MLT-kuttet i 2025: `mlt_kutt_2025`

Fallet i antall deltakere på midlertidig lønnstilskudd (MLT) fra mai til desember 2025, for Navs 12 fylkesenheter. Bygget fra Navs åpne statistikk. Et utkast, ikke en ferdig behandlingsvariabel.

| Datasett | Innhold | Rader |
|---|---|---|
| `mlt_kutt_2025` | Én rad per fylkesenhet, nøkkel `nav_fylke_kode` | 12 |

```r
data(mlt_kutt_2025)

# Kutt for en fylkeskode fra registerdata
mlt_kutt_2025$kutt_pst[match("03", mlt_kutt_2025$nav_fylke_kode)]
# [1] 77.8
```

**Fire ting å være klar over:**

- **Realisert fall, ikke en regel.** `kutt_pst` er selv et utfall av kuttet.
- **Sesongen er ikke tatt ut.** `fall_pst_2024` gir endringen i de samme månedene året før. Nordland falt 20 prosent i 2024 og 18 prosent i 2025.
- **Akershus er delt på kommune.** Bærum, Asker og Jevnaker til Nav Vest-Viken, Lunner til Nav Innlandet, resten til Nav Øst-Viken. Desembertallene for de to Viken-enhetene hviler på undertrykte celler (`anslag`). 2024-tall mangler for de tre enhetene.
- **Geografi.** Ikke sjekket om åpne data plasserer deltakeren etter bosted eller kontor.

**Kilde:** Navs åpne statistikk over tiltaksdeltakere (TILT-filene på nav.no), lastet ned 2026-12-04. Rensing i `firms/code/R/2026-12-04_02_open_data_build.R`, prep i `data-raw/prep_mlt_kutt_2025.R`.

## Funksjoner

### `norwegian_to_ascii()`

Konverterer norske særtegn (`æøå`) til ASCII-ekvivalenter (`ae`/`o`/`a`). Nyttig for systemer som ikke håndterer UTF-8.

```r
norwegian_to_ascii("Ålesund og Ærverdige Ørn")
# [1] "Alesund og Aerverdige Orn"
```

### `struktur()`

Tar ut dimensjonen til et datasett (kolonnenavn, R-klasser og `nrow x ncol`) uten å vise faktiske tall.

```r
struktur(iris)
# Dimensjon: 150 rader x 5 kolonner
#       variabel    type
# 1 Sepal.Length numeric
# 2  Sepal.Width numeric
# ...

# Med meta = TRUE legges n_unique og n_na til
struktur(mtcars, meta = TRUE)
```

## Utvikling

Pakken har ingen `Imports` eller `Suggests` — kun `R (>= 3.5)`. `devtools` er
bevisst ikke i bruk; `roxygen2` gjør dokumentasjonsjobben alene, og resten
dekkes av R-ens innebygde verktøy.

```r
roxygen2::roxygenise(".")   # Regenerer man/ og NAMESPACE
```

```bash
R CMD build .
R CMD INSTALL -l <lib> helper_*.tar.gz
R CMD check --no-manual helper_*.tar.gz
```
