# Step 2 audit, note 2. Verify the full fitted profile set, then membership
# of the AI-only fitted levels in exactly its AI subset.
structure_check <- function(all_fit, ai_fit) {
  inspect <- function(f) {
    p <- getME(f, "flist")$profile
    deck <- getME(f, "flist")$deck_nr
    nr <- range(table(p))
    one <- nrow(unique(data.frame(p, deck))) == nlevels(p)
    list(count = nlevels(p), ratings = as.numeric(nr), single_deck = one,
         pass = one && nr[1] >= 23 && nr[2] <= 28)
  }
  all <- inspect(all_fit)
  ai <- inspect(ai_fit)
  frame <- model.frame(all_fit)
  ai_levels <- unique(as.character(frame$profile[frame$ent_hum == 0 & frame$ent_cp == 0]))
  match_ai <- setequal(levels(getME(ai_fit, "flist")$profile), ai_levels)
  list(M1 = all, M2 = ai, matches_ai_subset = match_ai,
       full_pass = all$pass && all$count == 132, ai_pass = ai$pass && match_ai)
}
variances <- function(a) lapply(a$fits, function(f) {
  vc <- as.data.frame(VarCorr(f))
  as.list(setNames(vc$vcov, vc$grp))
})
df_gate <- function(tab) is.finite(tab$se) & tab$se > 0 & is.finite(tab$df) & tab$df > 2
focal_table <- function(a, term) do.call(rbind, lapply(a$fits, function(f) {
  tab <- coef(summary(f))
  data.frame(estimate = tab[term, "Estimate"], se = tab[term, "Std. Error"], df = tab[term, "df"])
}))

crossed_cell <- function(key, term, a, structure_ok) {
  base <- anchors[[key]]
  data <- sets[[key]]
  weight <- setNames(1, term)
  robust <- cr2(base, data, term)
  details <- list(variance_components = variances(a), diagnostics = a$diagnostics,
                  deck_cr2 = robust, anchor_satterthwaite = contrast(base, weight, TRUE))
  steps <- reason <- alt <- NULL
  if (a$pass) {
    tab <- focal_table(a, term)
    details$crossed_focal <- tab
    bad <- !df_gate(tab)
    if (any(bad)) {
      at_boundary <- vapply(details$variance_components, "[[", 0.0, "deck_nr") < 1e-8
      if (all(at_boundary[bad])) {
        steps <- c("F-singular" = "df gate at deck boundary")
        refit <- mixed(update(models[[key]], . ~ . + (1 | profile)), data,
                       bobyqa = !is.null(a$fallback))
        details$without_deck <- list(variance_components = variances(refit),
                                     diagnostics = refit$diagnostics)
        if (refit$pass) tab <- focal_table(refit, term)
        if (!refit$pass || !all(df_gate(tab))) reason <- "Refit without deck failed fit or df gate"
      } else reason <- "Focal df gate failed away from the deck boundary"
    }
    if (is.null(reason)) {
      alt <- pool(tab$estimate, tab$se^2, tab$df)
      details$crossed <- alt
      if (!structure_ok) {
        steps <- c(steps, "F-cr2" = "profile structure")
        alt <- robust
        if (!all(df_gate(robust$slices))) reason <- "Deck CR2 failed the df gate"
      }
    }
  }
  c(cell(contrast(base, weight), alt, base, a, failed = reason, fallback = steps,
         gate = list(profile_structure = structure_ok)), details)
}
run_check <- function() {
  crossed <- Map(function(f, d) mixed(update(f, . ~ . + (1 | deck_nr) + (1 | profile)), d),
                 models, sets)
  structure <- Map(structure_check, crossed$M1$fits, crossed$M2$fits)
  full <- all(vapply(structure, "[[", TRUE, "full_pass"))
  sub <- full && all(vapply(structure, "[[", TRUE, "ai_pass"))
  cells <- list(m1_human_crossed = crossed_cell("M1", "ent_hum", crossed$M1, full),
                m2_status_crossed = crossed_cell("M2", "status_high", crossed$M2, sub))
  counts <- sapply(c(ai = "ent_ai", program = "ent_cp", human = "ent_hum"),
                   function(k) length(unique(obs$profile[obs[[k]] == 1])))
  list(n_rows = nrow(obs), ai_rows = sum(obs$ent_ai), cells = cells, structure = structure,
       profiles = as.list(counts), crossed_absence = absence(crossed, TRUE))
}
