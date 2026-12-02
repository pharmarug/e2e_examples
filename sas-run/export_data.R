# Export the example data used on the site to SAS transport files (XPT v5)
# so the SAS code blocks can run against the same data as the R code.
#   sas-run/data/sdtm/*.xpt   <- pharmaversesdtm
#   sas-run/data/adam/*.xpt   <- pharmaverseadam (+ tern example ADTTE)
library(haven)

out <- function(lib) {
  d <- file.path("sas-run", "data", lib); dir.create(d, showWarnings = FALSE, recursive = TRUE); d
}

clean <- function(df) {
  df <- as.data.frame(df)
  for (v in names(df)) {
    x <- df[[v]]
    if (is.factor(x)) x <- as.character(x)
    if (inherits(x, "POSIXt")) x <- as.numeric(x) + 315619200   # -> SAS datetime
    else if (inherits(x, "Date")) x <- as.numeric(x) + 3653      # -> SAS date
    if (is.character(x)) x <- ifelse(is.na(x), "", substr(enc2utf8(x), 1, 200))
    if (is.logical(x)) x <- as.numeric(x)
    lab <- attr(df[[v]], "label")
    if (!is.null(lab)) attr(x, "label") <- substr(lab, 1, 40)
    if (inherits(df[[v]], "Date")) attr(x, "format.sas") <- "DATE9"
    if (inherits(df[[v]], "POSIXt")) attr(x, "format.sas") <- "DATETIME20"
    df[[v]] <- x
  }
  names(df) <- toupper(names(df))
  df
}

write <- function(df, lib, name) {
  df <- clean(df)
  long <- names(df)[nchar(names(df)) > 8]
  if (length(long)) {
    message(name, ": dropping >8-char vars: ", paste(long, collapse = ", "))
    df <- df[setdiff(names(df), long)]
  }
  write_xpt(df, file.path(out(lib), paste0(name, ".xpt")), version = 5,
            name = toupper(name))
  cat(sprintf("%-5s %-8s %6d obs %4d vars\n", lib, name, nrow(df), ncol(df)))
}

for (d in c("dm", "ae", "lb", "vs", "ex", "ds", "suppdm", "suppae", "cm", "mh"))
  write(getExportedValue("pharmaversesdtm", d), "sdtm", d)

for (d in c("adsl", "adae", "advs", "adlb"))
  write(getExportedValue("pharmaverseadam", d), "adam", d)
write(pharmaverseadam::adtte_onco, "adam", "adtte")
write(pharmaverseadam::adtr_onco,  "adam", "adtr")

# tern's synthetic ADTTE (used by the KM / forest plot pages) in its own library
write(tern::tern_ex_adtte, "adamtern", "adtte")
write(tern::tern_ex_adsl,  "adamtern", "adsl")
