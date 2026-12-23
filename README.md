# SAS ⇄ R 临床试验端到端案例 (Quarto website)

End-to-end clinical trial examples showing equivalent SAS and R (pharmaverse / NEST)
code for the same task, side by side. The aim is not a one-way migration but to
support hybrid SAS + R workflows: the tool choice stays with the user.
Every example shows the **SAS** and **R (pharmaverse / NEST)** code that do the
same work, in tabs: **并排对比 Side by side | SAS | R**.

Sections: 入门 Basics · SDTM · ADaM · TLG · QC & 工作流.

## Build

```bash
quarto preview          # live preview
quarto render           # full build -> _site/
```

R chunks are executed (`freeze: auto`, cached in `_freeze/`). Required packages:
admiral, pharmaversesdtm, pharmaverseadam, xportr, metacore, metatools, haven,
rtables, tern, rlistings, chevron, dplyr, tidyr, lubridate, survival, ggplot2.

## How the SAS/R tabs work

See `CONTRIBUTING.md`. A `::: {.sas-r}` div containing a ```` ```sas ```` block
followed by an R chunk is converted by `filters/sas-r.lua` into the tabset.
SAS highlighting comes from `assets/sas.xml`.

## SAS output (SAS OnDemand for Academics)

The SAS blocks can be run for real and their output shown next to the R output.

```bash
Rscript sas-run/export_data.R              # once: example data -> sas-run/data/*.xpt
python3 sas-run/extract_sas.py             # SAS blocks -> sas-run/programs/, manifest.json
python3 sas-run/run_oda.py --cfg oda_ap1   # run on ODA -> sas-output/  (--page, --force)
quarto render
```

saspy connection configs (one per ODA region) are in `~/.config/saspy/sascfg_personal.py`;
credentials go in `~/.authinfo` (`oda user <id> password <pw>`, `chmod 600`).
Output files are keyed by a hash of the SAS code, so editing a SAS block hides
its old output until it is re-run. Blocks that only make sense in a real
project (`%include`, `PROC IMPORT` of external files, ...) are not run.

## License

Copyright © 2026 pharmarug.

This project is licensed under the [Apache License 2.0](LICENSE).
