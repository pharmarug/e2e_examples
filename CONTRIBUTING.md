# Authoring conventions for this site

Quarto website comparing SAS and R (pharmaverse / NEST) for clinical programming,
based on the tutorial 《SAS2R临床试验实战教程》 (PDF in repo root).

## SAS vs R comparison blocks

Wrap one SAS code block followed by one (or more) R chunks in a `.sas-r` div:

````markdown
::: {.sas-r}
```sas
proc sort data=sdtm.ae out=ae_sorted; by usubjid aestdtc; run;
```

```{r}
ae_sorted <- ae %>% arrange(USUBJID, AESTDTC)
head(ae_sorted)
```
:::
````

`filters/sas-r.lua` turns this into a tabset: **并排对比 Side by side | SAS | R**.
Everything before the first R chunk is the SAS side; the R chunk(s) and their
output are the R side. Output is shown full-width under the side-by-side columns.

Rules:

- SAS blocks use the plain ```` ```sas ```` fence (static; highlighted via `assets/sas.xml`).
- R chunks are executed (` ```{r} `). Keep printed output short (`head()`, `count()`, a table).
  Use `#| eval: false` only for code that cannot run here (needs files on disk,
  `diffdf`, `sdtm.oak`, a Shiny app, etc.) and say so in the prose.
- Keep code lines ≤ ~70 characters so the two columns don't need much scrolling.
- Use R-only blocks (no `.sas-r`) for setup chunks and for things with no SAS counterpart.
- Prose in Simplified Chinese (like the tutorial); code comments may be Chinese or English.
- "SAS 程序员提示" → `::: {.callout-tip}` with `## SAS 程序员提示` heading.
- Each page ends with `## 练习任务` (the tutorial's exercises).
- Page front matter: `title:` (Chinese) and `subtitle:` ("Day N · ...").

## Data

- SDTM: `pharmaversesdtm::dm`, `ae`, `vs`, `lb`, `ex`, `ds`, `suppdm`, ...
- ADaM (for TLG pages): `pharmaverseadam::adsl`, `adae`, `advs`, `adtte_onco`, ...
- Installed: admiral 1.5, pharmaversesdtm 1.5, pharmaverseadam 1.3, xportr 0.5,
  metacore 0.3, metatools 0.3, rtables 0.6.17, tern 0.9.13, rlistings 0.2.13,
  chevron 0.2.15, survival, ggplot2, haven, admiralonco.
  NOT installed: diffdf, sdtm.oak.

## Render

`quarto render <file>.qmd` for one page, `quarto render` for the whole site (output in `_site/`).
