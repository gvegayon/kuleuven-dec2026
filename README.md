# Expanding the ERGM Framework: Modeling Interrelated Health Outcomes with Jointly-Distributed Binary Data

**George G. Vega Yon**, Thomas W. Valente, Jacob Kean, and Mary Jo Pugh

Seminar, KU Leuven, Leuven, Belgium (December 2026)

Slides: <https://ggv.cl/kuleuven-dec2026>

## Abstract

Health studies often record several binary outcomes for the same person over time, such as whether an adolescent uses alcohol, tobacco, or marijuana at each wave of a survey. These outcomes are rarely independent: some tend to occur together, and having one can make starting another more likely. Common approaches, such as fitting a separate logistic regression for each outcome, ignore these dependencies. Others, such as structural equation models or multivariate regression, can capture them but are less suited to asking questions about specific patterns of co-occurrence and transition.

This talk presents an extension of exponential-family random graph models (ERGMs) that treats each individual's outcomes as a small bipartite network linking the person to the outcomes they experience. Within this framework, researchers can specify *motifs* that answer substantive questions directly: How common is the co-occurrence of two outcomes? Does it differ by sex? How likely is the transition from using one substance to using two? When the model contains no motifs involving more than one outcome, it reduces to a set of independent logistic regressions. The model is a pooled (multilevel) ERGM that assumes independence between individuals and is fitted by exact maximum likelihood.

We introduce the `defm` R package (Discrete Exponential-Family Models), built on the **barry** C++ library, which implements the model and supports problems with up to about 30 binary entries per individual. We illustrate the approach with data from the SNS study of adolescent substance use (Valente et al., 2013), fitting cross-sectional and panel models of alcohol, tobacco, and marijuana use with peer exposure as a covariate. The results show strong co-occurrence among all three substances and transitions from alcohol to tobacco and from tobacco to marijuana. We close with next steps: simulation studies, a CRAN release, and relaxing the independence assumption between individuals, as in autologistic actor attribute models (ALAAMs).

## About the speaker

George G. Vega Yon, Ph.D., is an Associate Research Professor in the Division of Epidemiology at the University of Utah, with adjunct appointments in Population Health Sciences and the Kahlert School of Computing. He develops statistical and computational methods for studying networks and complex systems, with particular expertise in exponential-family random graph models, agent-based simulation, and mechanistic machine learning. Dr. Vega Yon develops open-source tools for network analysis, simulation, and high-performance computing, including epiworld, ergmito, netdiffuseR, rgexf, and slurmR. His work also focuses on making advanced statistical and computational methods accessible to broader scientific and public audiences. He has served both the Chilean and U.S. governments on education, pension, and public-health policy, most recently as a data scientist with CDC's Center for Forecasting and Outbreak Analytics. He holds an M.A. in Public Policy from Universidad Adolfo Ibáñez, an M.Sc. in Economics from Caltech, and a Ph.D. in Biostatistics from USC.

<https://ggvy.cl>

## Software

- `defm`: <https://github.com/UofUEpiBio/defm>
- `barry`: <https://github.com/USCbiostats/barry>

## Building the slides

The slides are written in Quarto (`index.qmd`) and rendered as a reveal.js presentation. Rendering requires R with the `defm` package installed:

```sh
quarto render index.qmd
```
