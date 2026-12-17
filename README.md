# One Thing Leads to Another: Modeling Co-occurring and Sequential Behaviors with Exponential-Family Models

**George G. Vega Yon**

Coauthors on this work: Thomas W. Valente, Jacob Kean, and Mary Jo Pugh

Seminar, KU Leuven, Leuven, Belgium (December 15, 2026)

Slides: <https://ggvy.cl/slides/kuleuven-dec2026>

Third part of the session, *A brief intro to egocentric ERGMs* ([`intro-ego-ergms.qmd`](intro-ego-ergms.qmd)): <https://ggvy.cl/slides/kuleuven-dec2026-ergm>

## Abstract

Smoking rarely happens in isolation from other behaviors. Substance-use behaviors tend to occur together, and starting one often makes starting another more likely. Yet a common approach, fitting a separate models for each behavior, treats them as independent. The same issue comes up in many other settings: pro-environmental actions such as recycling, eating less meat, and using public transport; the adoption of technologies such as solar panels and electric cars; and pro-social behaviors such as donating and volunteering. In each case, two questions matter: which behaviors go together (co-occurrence), and does one lead to another over time (transitions)?

This talk presents an extension of exponential-family random graph models (ERGMs), a framework from social network analysis, for modeling several binary behaviors jointly. Each person's behaviors are treated as a small network linking the person to what they do. This lets researchers test specific patterns directly, such as "A and B together," "A and B, more so among women," or "A last year, then A and B this year," while controlling for the usual covariates. I illustrate the approach with longitudinal data on adolescent alcohol, tobacco, and marijuana use, showing how the three behaviors cluster and how use of one leads to another, and discuss applications to other behavioral domains. The method is available in the open-source R package `defm`.

## About the speaker

George G. Vega Yon, Ph.D., is an Associate Research Professor in the Division of Epidemiology at the University of Utah, with adjunct appointments in Population Health Sciences and the Kahlert School of Computing. He develops statistical and computational methods for studying networks and complex systems, with particular expertise in exponential-family random graph models, agent-based simulation, and mechanistic machine learning. Dr. Vega Yon develops open-source tools for network analysis, simulation, and high-performance computing, including epiworld, ergmito, netdiffuseR, rgexf, and slurmR. His work also focuses on making advanced statistical and computational methods accessible to broader scientific and public audiences. He has served both the Chilean and U.S. governments on education, pension, and public-health policy, most recently as a data scientist with CDC's Center for Forecasting and Outbreak Analytics. He holds an M.A. in Public Policy from Universidad Adolfo Ibáñez, an M.Sc. in Economics from Caltech, and a Ph.D. in Biostatistics from USC.

<https://ggvy.cl>

## Software

- `defm`: <https://github.com/UofUEpiBio/defm>
- `barry`: <https://github.com/USCbiostats/barry>

## Building the slides

The session has three parts: this talk (`index.qmd`), a colleague's presentation, and a brief intro to egocentric ERGMs (`intro-ego-ergms.qmd`). Both decks are written in Quarto, rendered as reveal.js presentations, and share the LaTeX macros in `_macros.qmd`. Rendering `index.qmd` requires R with the `defm` package installed:

```sh
quarto render index.qmd
quarto render intro-ego-ergms.qmd
```

The egocentric ERGM example in `intro-ego-ergms.qmd` uses synthetic data. `scripts/ego-ergm-example.R` simulates the data, fits the models with `ergm.ego`, and writes the figures (`fig/ego-*.png`) and `data/ego-ergm-example.rds`, which the slides read. Rendering needs only `knitr` and `kableExtra`; re-running the script (about 5 minutes) also needs `ergm.ego`, `netplot`, `igraph`, `intergraph`, and `ggplot2`:

```sh
Rscript scripts/ego-ergm-example.R
```
