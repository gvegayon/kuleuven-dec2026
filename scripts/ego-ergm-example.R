# Egocentric ERGM example for intro-ego-ergms.qmd.
#
# Everything here is SYNTHETIC. A population network of meal partners is
# simulated from a known ERGM, a random sample of egos is drawn from it, and
# ergm.ego models are fitted to the sample. The script writes:
#
#   - fig/ego-*.png:                 netplot figures used in the slides.
#   - data/ego-ergm-example.rds:     tables, fitted coefficients, and GOF
#                                    summaries read by the slides.
#
# Run from the project root:  Rscript scripts/ego-ergm-example.R
#
# Lines like `## ---- label ----` mark the code shown in the appendix of the
# slides (read with knitr::read_chunk()).

## ---- ego-libs ----
suppressPackageStartupMessages({
  library(ergm.ego)
  library(netplot)
  library(igraph, exclude = c("%c%", "%s%"))
})

dir.create("data", showWarnings = FALSE)
set.seed(20261213)

# Colours shared by all figures.
diet_levels <- c("Omnivore", "Vegetarian", "Vegan")
diet_colors <- c(
  Omnivore   = "#9ca3af",
  Vegetarian = "#e69f00",
  Vegan      = "#009e73"
)

# 1. Population network (the thing we never observe) ---------------------------

## ---- ego-sim-population ----
N <- 2000

diet   <- sample(diet_levels, N, replace = TRUE, prob = c(.75, .17, .08))
active <- sample(c("No", "Yes"), N, replace = TRUE, prob = c(.6, .4))

net0 <- network.initialize(N, directed = FALSE)
net0 %v% "diet"   <- diet
net0 %v% "active" <- active

# True model. Factor levels are sorted alphabetically by ergm:
# Omnivore, Vegan, Vegetarian.
truth <- c(
  edges                      = -7.0,
  nodefactor.diet.Vegan      = -0.4,
  nodefactor.diet.Vegetarian = -0.2,
  nodematch.diet.Omnivore    = 0.3,
  nodematch.diet.Vegan       = 2.0,
  nodematch.diet.Vegetarian  = 1.4,
  nodematch.active           = 0.6,
  gwesp.fixed.0.5            = 1.4
)

pop <- simulate(
  net0 ~ edges + nodefactor("diet", levels = -1) +
    nodematch("diet", diff = TRUE) + nodematch("active") +
    gwesp(0.5, fixed = TRUE),
  coef    = truth,
  seed    = 1,
  control = control.simulate.formula(MCMC.burnin = 5e6)
)

## ---- ego-misc-0 ----
# 2. Egocentric sample ---------------------------------------------------------

## ---- ego-sim-sample ----
pop_egor <- as.egor(pop)
ego_sample <- sample(pop_egor, 300)

## ---- ego-misc-0b ----
# After sampling, the ego table is a survey design (with sampling weights);
# the ego attributes live in $variables.
egos <- as.data.frame(ego_sample$ego$variables)

# Mean degree in the sample, for the slides.
n_alters <- table(factor(ego_sample$alter$.egoID, levels = egos$.egoID))

## ---- ego-misc-1 ----
# 3. Models --------------------------------------------------------------------

## ---- ego-fit ----
ctrl <- control.ergm.ego(ergm = control.ergm(seed = 1))

# Example 1: no alter-alter ties needed.
fit1 <- ergm.ego(
  ego_sample ~ edges + nodefactor("diet", levels = -1) +
    nodematch("diet", diff = TRUE, levels = -1),
  popsize = N,
  control = ctrl
)

# Example 2: a health behavior, without and with closure.
fit2a <- ergm.ego(
  ego_sample ~ edges + nodefactor("diet", levels = -1) +
    nodematch("diet", diff = TRUE, levels = -1) + nodematch("active"),
  popsize = N,
  control = ctrl
)

fit2b <- ergm.ego(
  ego_sample ~ edges + nodefactor("diet", levels = -1) +
    nodematch("diet", diff = TRUE, levels = -1) + nodematch("active") +
    gwesp(0.5, fixed = TRUE),
  popsize = N,
  control = ctrl
)

## ---- ego-misc-2 ----

coef_table <- function(fit) {
  s <- summary(fit)$coefficients
  s <- s[!grepl("netsize.adj", rownames(s)), , drop = FALSE]
  data.frame(
    term      = rownames(s),
    estimate  = s[, "Estimate"],
    se        = s[, "Std. Error"],
    pvalue    = s[, "Pr(>|z|)"],
    row.names = NULL
  )
}

# 4. Goodness of fit -----------------------------------------------------------

gof_table <- function(fit, what) {
  g <- gof(fit, GOF = what, control = control.gof.ergm(seed = 1))
  # Proportions: of egos with degree k, or of ties with k shared partners.
  obs <- g[[grep("^pobs", names(g))[1]]]
  sim <- g[[grep("^psim", names(g))[1]]]
  data.frame(
    k     = suppressWarnings(as.integer(sub("^[^0-9]*", "", names(obs)))),
    obs   = as.numeric(obs),
    lower = apply(sim, 2, quantile, probs = .025),
    mean  = colMeans(sim),
    upper = apply(sim, 2, quantile, probs = .975)
  )
}

gof_esp_a <- gof_table(fit2a, "espartners")
gof_esp_b <- gof_table(fit2b, "espartners")

# 5. Figures -------------------------------------------------------------------

## ---- ego-graphs ----
# Build an igraph with several ego networks (ego + alters [+ alter-alter
# ties]) as separate components.
ego_graphs <- function(eg, eg_egos, ids, aaties = TRUE) {
  vs <- NULL
  es <- NULL
  for (i in ids) {
    a <- eg$alter[eg$alter$.egoID == i, ]
    e <- eg_egos[eg_egos$.egoID == i, ]
    vid <- c(paste0(i, "-ego"), paste0(i, "-", a$.altID))
    vs <- rbind(
      vs,
      data.frame(
        name  = vid,
        diet  = c(e$diet, a$diet),
        isego = c(TRUE, rep(FALSE, nrow(a)))
      )
    )
    es <- rbind(es, data.frame(from = vid[1], to = vid[-1]))
    if (aaties) {
      aa <- eg$aatie[eg$aatie$.egoID == i, ]
      if (nrow(aa))
        es <- rbind(
          es,
          data.frame(
            from = paste0(i, "-", aa$.srcID),
            to   = paste0(i, "-", aa$.tgtID)
          )
        )
    }
  }
  graph_from_data_frame(es, directed = FALSE, vertices = vs)
}

## ---- ego-plot ----
plot_egos <- function(g, layout) {
  nplot(
    g,
    layout             = layout,
    vertex.color       = diet_colors[V(g)$diet],
    vertex.size        = ifelse(V(g)$isego, 3, 1.5),
    vertex.size.range  = c(.02, .05, 1),
    vertex.frame.color = ifelse(V(g)$isego, "black", "white"),
    vertex.label       = NULL,
    vertex.nsides      = 50,
    edge.color         = ~ego(alpha = .9, col = "gray25") + alter(alpha = .9),
    edge.width         = 1.5,
    edge.curvature     = 0
  )
}

## ---- ego-misc-3 ----

diet_legend <- function(p) {
  nplot_legend(
    p,
    labels = diet_levels,
    pch    = 21,
    gp     = grid::gpar(fill = diet_colors[diet_levels], col = "white"),
    packgrob.args = list(side = "right")
  )
}

# Pick egos with a few vegetarian/vegan contacts and a moderate degree, so the
# figure shows both homophily and closure.
deg <- as.numeric(n_alters[as.character(egos$.egoID)])
cand <- egos[deg >= 4 & deg <= 8, ]
pick <- c(
  head(cand$.egoID[cand$diet == "Vegan"], 2),
  head(cand$.egoID[cand$diet == "Vegetarian"], 2),
  head(cand$.egoID[cand$diet == "Omnivore"], 4)
)

g_aa <- ego_graphs(ego_sample, egos, pick, aaties = TRUE)

# Same layout in both figures: compute it on the graph with alter-alter ties,
# then place each ego network in a 4 x 2 grid.
lay <- matrix(0, vcount(g_aa), 2)
comp_id <- sub("-.*", "", V(g_aa)$name)
for (j in seq_along(pick)) {
  idx <- which(comp_id == as.character(pick[j]))
  sub_g <- induced_subgraph(g_aa, idx)
  l <- layout_with_kk(sub_g)
  l <- scale(l, scale = FALSE)
  l <- l / max(abs(l))
  lay[idx, 1] <- l[, 1] + ((j - 1) %% 4) * 2.6
  lay[idx, 2] <- l[, 2] - ((j - 1) %/% 4) * 2.6
}

png("fig/ego-nets-aa.png", width = 1600, height = 900, res = 150)
print(diet_legend(plot_egos(g_aa, lay)))
dev.off()

# Concept figure: a small population network with a few sampled egos. The
# sampled egos and their ties are highlighted; the rest is unobserved.
small <- simulate(
  network.initialize(70, directed = FALSE) ~ edges + gwesp(0.5, fixed = TRUE),
  coef    = c(-3.6, 0.8),
  seed    = 3,
  control = control.simulate.formula(MCMC.burnin = 1e5)
)
g_small <- intergraph::asIgraph(small)
V(g_small)$diet <- sample(diet_levels, 70, replace = TRUE, prob = c(.6, .25, .15))
# Four egos with 3 to 5 alters, far enough apart that their ego networks do
# not overlap.
cands <- sample(which(degree(g_small) %in% 3:5))
dist_small <- distances(g_small)
sampled <- cands[1]
for (i in cands[-1])
  if (length(sampled) < 4 && all(dist_small[i, sampled] >= 3))
    sampled <- c(sampled, i)

# Observed: ties from a sampled ego to its alters, and ties among the alters of
# the same ego.
el <- ends(g_small, E(g_small), names = FALSE)
E(g_small)$seen <- FALSE
for (i in sampled) {
  nb <- c(i, as.integer(neighbors(g_small, i)))
  E(g_small)$seen <- E(g_small)$seen | (el[, 1] %in% nb & el[, 2] %in% nb)
}
seen_v <- unique(c(sampled, unlist(adjacent_vertices(g_small, sampled))))

lay_small <- layout_with_fr(g_small)

p_pop <- nplot(
  g_small,
  layout             = lay_small,
  vertex.color       = ifelse(
    seq_len(70) %in% seen_v,
    diet_colors[V(g_small)$diet],
    "#c4c8cf"
  ),
  vertex.nsides      = 50,
  vertex.size        = ifelse(seq_len(70) %in% sampled, 3, 1.5),
  vertex.size.range  = c(.015, .04, 1),
  vertex.frame.color = ifelse(seq_len(70) %in% sampled, "black", "white"),
  vertex.label       = NULL,
  edge.color         = ifelse(E(g_small)$seen, "gray20", "#b8bdc6"),
  edge.width         = ifelse(E(g_small)$seen, 2, 1),
  edge.curvature     = 0
)

png("fig/ego-concept.png", width = 1100, height = 900, res = 150)
print(diet_legend(p_pop))
dev.off()

# GOF figures: observed (dots) vs 95% band simulated from the fitted model.
gof_plot <- function(d, xlab, ylab, kmax) {
  d <- d[!is.na(d$k) & d$k <= kmax, ]
  ggplot2::ggplot(d, ggplot2::aes(x = k)) +
    ggplot2::geom_ribbon(
      ggplot2::aes(ymin = lower, ymax = upper),
      fill = "gray80"
    ) +
    ggplot2::geom_line(ggplot2::aes(y = mean), color = "gray40") +
    ggplot2::geom_point(ggplot2::aes(y = obs), color = "#890000", size = 3) +
    ggplot2::labs(x = xlab, y = ylab) +
    ggplot2::theme_minimal(base_size = 16)
}

gof_esp <- rbind(
  cbind(gof_esp_a, model = "Without closure"),
  cbind(gof_esp_b, model = "With closure (gwesp)")
)
gof_esp$model <- factor(gof_esp$model, unique(gof_esp$model))
ggplot2::ggsave(
  "fig/ego-gof-esp.png",
  gof_plot(gof_esp, "Shared partners of a tie", "Proportion of ties", 4) +
    ggplot2::facet_wrap(~model),
  width  = 8,
  height = 3.6,
  dpi    = 150
)

# 6. Save what the slides need -------------------------------------------------

# Two example egos for the data-structure slide, with short IDs.
ex_ids <- pick[c(1, 3)]
ex_egos <- egos[match(ex_ids, egos$.egoID), c(".egoID", "diet", "active")]
ex_alters <- as.data.frame(
  ego_sample$alter[ego_sample$alter$.egoID %in% ex_ids, c(".egoID", ".altID", "diet", "active")]
)
ex_aaties <- as.data.frame(ego_sample$aatie[ego_sample$aatie$.egoID %in% ex_ids, ])
ex_aaties <- ex_aaties[ex_aaties$.srcID < ex_aaties$.tgtID, ]

alter_key <- paste(ex_alters$.egoID, ex_alters$.altID)
alter_lab <- ave(seq_along(alter_key), ex_alters$.egoID, FUN = seq_along)
alter_lab <- setNames(LETTERS[alter_lab], alter_key)
ex_aaties$.srcID <- alter_lab[paste(ex_aaties$.egoID, ex_aaties$.srcID)]
ex_aaties$.tgtID <- alter_lab[paste(ex_aaties$.egoID, ex_aaties$.tgtID)]
ex_alters$.altID <- alter_lab[alter_key]

ego_lab <- setNames(seq_along(ex_ids), ex_ids)
ex_egos$.egoID   <- ego_lab[as.character(ex_egos$.egoID)]
ex_alters$.egoID <- ego_lab[as.character(ex_alters$.egoID)]
ex_aaties$.egoID <- ego_lab[as.character(ex_aaties$.egoID)]

results <- list(
  N         = N,
  n_egos    = nrow(ego_sample$ego),
  n_alters  = nrow(ego_sample$alter),
  # Alter-alter ties are stored in both directions.
  n_aaties  = sum(ego_sample$aatie$.srcID < ego_sample$aatie$.tgtID),
  mean_deg  = mean(n_alters),
  diet_pct  = prop.table(table(factor(egos$diet, diet_levels))),
  egos      = ex_egos,
  alters    = ex_alters,
  aaties    = ex_aaties,
  truth     = truth,
  fit1      = coef_table(fit1),
  fit2a     = coef_table(fit2a),
  fit2b     = coef_table(fit2b),
  gof_esp_a = gof_esp_a,
  gof_esp_b = gof_esp_b
)

saveRDS(results, "data/ego-ergm-example.rds")

print(results[c("n_egos", "n_alters", "n_aaties", "mean_deg", "diet_pct")])
print(results$fit1)
print(results$fit2a)
print(results$fit2b)
