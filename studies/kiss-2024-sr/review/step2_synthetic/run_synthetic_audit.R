#!/usr/bin/env Rscript
# Synthetic executability audit for kiss-2024-sr (Step 2C)
# Generates small schema-faithful synthetic datasets (and full-size timing benchmarks)
# and executes every specification, gate, optimizer ladder step, fallback, contrast,
# cross-check, and edge case in protocol/tier1_plan.md.

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lme4)
  library(lmerTest)
  library(jsonlite)
})

cat("R version:", R.version.string, "\n")
cat("Packages loaded:",
    "lme4", as.character(packageVersion("lme4")),
    "lmerTest", as.character(packageVersion("lmerTest")),
    "dplyr", as.character(packageVersion("dplyr")),
    "tidyr", as.character(packageVersion("tidyr")),
    "readxl", as.character(packageVersion("readxl")),
    "jsonlite", as.character(packageVersion("jsonlite")), "\n\n")

# Helper: generate schema-faithful trial workbook data frame
gen_exp <- function(n_id, n_music_first, exp_num = 1L, seed = 100L) {
  set.seed(seed)
  ids <- seq_len(n_id) + 5L # simulate gaps/offset in ID range
  seq_flag <- c(rep(TRUE, n_music_first), rep(FALSE, n_id - n_music_first))

  # Participant random effects
  u_rt0   <- rnorm(n_id, 0, 60)
  u_rt1   <- rnorm(n_id, 0, 15)
  u_mood0 <- rnorm(n_id, 0, 0.5)
  u_mood1 <- rnorm(n_id, 0, 0.2)
  u_ar0   <- rnorm(n_id, 0, 0.5)
  u_ar1   <- rnorm(n_id, 0, 0.2)
  u_st0   <- rnorm(n_id, 0, 0.6)
  u_st1   <- rnorm(n_id, 0, 0.25)

  rows_list <- vector("list", n_id)
  for (i in seq_len(n_id)) {
    ord <- seq_flag[i]
    # Period 1 then Period 2 in workbook row order (one transition matching sequence)
    conds <- if (ord) c(TRUE, FALSE) else c(FALSE, TRUE)
    per_list <- vector("list", 2L)
    for (p in 1:2) {
      mp <- conds[p]
      abs_num <- if (mp) 0 else 1
      per_c <- if (p == 1) -0.5 else 0.5
      blk_list <- vector("list", 5L)
      for (b in 1:5) {
        tr <- 1:34
        # 3 no-go trials separated by >= 5 go trials
        nogo_pos <- c(5L, 16L, 28L)
        nogo <- rep(NA, 34L)
        nogo[nogo_pos] <- TRUE

        # 6 thought probes per block
        probe_pos <- sort(sample(1:34, 6L))
        tp <- rep(NA_integer_, 34L)
        ar <- rep(NA_integer_, 34L)
        mo <- rep(NA_integer_, 34L)

        # Simulate latent mood, arousal, states on probe trials
        m_lat <- 3.2 - 0.45 * abs_num - 0.1 * per_c + u_mood0[i] + u_mood1[i] * abs_num + rnorm(6, 0, 0.9)
        mo_val <- pmin(5L, pmax(1L, as.integer(round(m_lat))))
        a_lat <- 2.8 - 0.20 * abs_num + 0.45 * (mo_val - 3) - 0.1 * per_c + u_ar0[i] + u_ar1[i] * abs_num + rnorm(6, 0, 0.9)
        ar_val <- pmin(5L, pmax(1L, as.integer(round(a_lat))))

        # Multinomial logits for 1=MW, 2=TF, 3=ED, 4=MB
        st_val <- integer(6L)
        for (k in 1:6) {
          lp_mw <-  0.0 + 0.45 * abs_num - 0.35 * (mo_val[k] - 3) - 0.45 * (ar_val[k] - 3) + u_st0[i] + u_st1[i] * abs_num
          lp_tf <-  0.6 - 0.25 * abs_num + 0.35 * (mo_val[k] - 3) + 0.55 * (ar_val[k] - 3) - 0.5 * u_st0[i]
          lp_ed <- -0.4 - 0.35 * abs_num + 0.10 * (mo_val[k] - 3) - 0.15 * (ar_val[k] - 3)
          lp_mb <- -1.7 + 0.30 * abs_num - 0.40 * (ar_val[k] - 3)
          probs <- exp(c(lp_mw, lp_tf, lp_ed, lp_mb))
          probs <- probs / sum(probs)
          st_val[k] <- sample(1:4, 1L, prob = probs)
        }
        tp[probe_pos] <- st_val
        ar[probe_pos] <- ar_val
        mo[probe_pos] <- mo_val

        # Simulate RTs in seconds (typical ~0.52 s, some <0.1s, some >5s, ~2.6% blanks on go, ~30% blanks on nogo)
        rt_ms <- exp(log(510) + 0.02 * abs_num + 0.015 * per_c + u_rt0[i]/500 + u_rt1[i]*abs_num/500 + rnorm(34, 0, 0.22))
        # Add mood/arousal effect on probe rows
        rt_ms[probe_pos] <- rt_ms[probe_pos] - 12 * (mo_val - 3) - 18 * (ar_val - 3)
        rt_ms <- pmax(120, rt_ms)
        rt_s <- rt_ms / 1000

        # Inject a few <0.1 s and >5.0 s and blanks
        for (j in 1:34) {
          if (!is.na(nogo[j])) {
            if (runif(1) < 0.30) rt_s[j] <- NA_real_
          } else {
            u <- runif(1)
            if (u < 0.015) rt_s[j] <- NA_real_
            else if (u < 0.020) rt_s[j] <- runif(1, 0.01, 0.095)
            else if (u < 0.024) rt_s[j] <- runif(1, 5.1, 25.0)
          }
        }

        blk_list[[b]] <- data.frame(
          ID = ids[i],
          rt = rt_s,
          nogo = nogo,
          tp = tp,
          ar = ar,
          mo = mo,
          trial_number = tr,
          block_number = b,
          music_present = mp,
          presentation_order = ord,
          stringsAsFactors = FALSE
        )
      }
      per_list[[p]] <- do.call(rbind, blk_list)
    }
    rows_list[[i]] <- do.call(rbind, per_list)
  }
  df <- do.call(rbind, rows_list)
  if (exp_num == 1L) {
    names(df) <- c("ID", "Reaction time", "No-go trial", "Thought probe ",
                   "Arousal", "Mood", "trial number", "block number",
                   "Music-present", "presentation order")
  } else {
    names(df) <- c("ID", "reaction time", "no_go", "thought_response",
                   "arousal", "mood", "trial number", "block number",
                   "music-present", "presentation order")
  }
  df
}

# Standardise columns & verify structural row gates (section b.0)
prep_and_gate <- function(df, exp_num, expected_n) {
  names(df) <- trimws(tolower(names(df)))
  if (exp_num == 1L) {
    df <- df |> rename(
      id = `id`,
      rt_s = `reaction time`,
      nogo = `no-go trial`,
      state = `thought probe`,
      arousal = `arousal`,
      mood = `mood`,
      trial = `trial number`,
      block = `block number`,
      music_present = `music-present`,
      order = `presentation order`
    )
  } else {
    df <- df |> rename(
      id = `id`,
      rt_s = `reaction time`,
      nogo = `no_go`,
      state = `thought_response`,
      arousal = `arousal`,
      mood = `mood`,
      trial = `trial number`,
      block = `block number`,
      music_present = `music-present`,
      order = `presentation order`
    )
  }
  # Structural gates
  key_dup <- anyDuplicated(df[, c("id", "music_present", "block", "trial")])
  n_part <- length(unique(df$id))
  stopifnot(key_dup == 0L, n_part == expected_n)

  # Check 1 transition in row order matching sequence flag
  trans_ok <- all(vapply(split(df, df$id), function(g) {
    r <- rle(g$music_present)
    length(r$values) == 2L && identical(r$values[1L], g$order[1L]) &&
      all(r$lengths == 170L)
  }, logical(1)))
  stopifnot(trans_ok)

  # Check 5 blocks of 34, 3 TRUE nogo per block, 6 co-located probes per block
  blk_chk <- df |>
    group_by(id, music_present, block) |>
    summarise(
      n = n(),
      n_nogo = sum(!is.na(nogo) & nogo),
      n_nogo_non_true = sum(!is.na(nogo) & !nogo),
      n_tp = sum(!is.na(state)),
      n_ar = sum(!is.na(arousal)),
      n_mo = sum(!is.na(mood)),
      co_loc = all(is.na(state) == is.na(arousal) & is.na(state) == is.na(mood)),
      valid_codes = all(state[!is.na(state)] %in% 1:4) &&
                    all(arousal[!is.na(arousal)] %in% 1:5) &&
                    all(mood[!is.na(mood)] %in% 1:5),
      .groups = "drop"
    )
  stopifnot(
    all(blk_chk$n == 34L),
    all(blk_chk$n_nogo == 3L),
    all(blk_chk$n_nogo_non_true == 0L),
    all(blk_chk$n_tp == 6L),
    all(blk_chk$n_ar == 6L),
    all(blk_chk$n_mo == 6L),
    all(blk_chk$co_loc),
    all(blk_chk$valid_codes)
  )

  df <- df |> mutate(
    is_go = is.na(nogo),
    absent = as.numeric(!music_present),
    absent_c = absent - 0.5,
    X = as.numeric(music_present),
    period = ifelse(music_present == order, 1L, 2L),
    period_c = ifelse(period == 1L, -0.5, 0.5),
    order_f = factor(order),
    id_f = factor(id),
    rt_ms = rt_s * 1000,
    tot = 34L * (block - 1L) + trial
  )
  df
}

# G-MM gate & optimiser ladder (section b.0)
check_g_mm <- function(fit, coef_name = "absent", is_glmer = FALSE) {
  if (inherits(fit, "try-error") || is.null(fit)) return(list(pass = FALSE, reason = "fit_error"))
  opt_code <- fit@optinfo$conv$opt
  if (is.null(opt_code) || opt_code != 0L) return(list(pass = FALSE, reason = paste("opt_code", opt_code)))
  lme4_msgs <- fit@optinfo$conv$lme4$messages
  # Ignore singular-fit messages only
  if (!is.null(lme4_msgs)) {
    non_sing <- lme4_msgs[!grepl("singular", lme4_msgs, ignore.case = TRUE)]
    if (length(non_sing) > 0L) {
      return(list(pass = FALSE, reason = paste(non_sing, collapse = "; ")))
    }
  }
  cf <- fixef(fit)
  if (!all(is.finite(cf)) || !(coef_name %in% names(cf))) {
    return(list(pass = FALSE, reason = "nonfinite_coef"))
  }
  sm <- summary(fit)$coefficients
  se <- sm[coef_name, "Std. Error"]
  if (!is.finite(se) || se <= 0) return(list(pass = FALSE, reason = "bad_se"))
  df_val <- NA_real_
  if (!is_glmer) {
    df_val <- sm[coef_name, "df"]
    if (!is.finite(df_val) || df_val <= 0) return(list(pass = FALSE, reason = "bad_df"))
  }
  list(pass = TRUE, singular = isSingular(fit, tol = 1e-4), est = unname(cf[coef_name]),
       se = unname(se), df = unname(df_val), opt_code = opt_code)
}

fit_mm_ladder <- function(formula, data, is_glmer = FALSE, coef_name = "absent", force_all_opts = FALSE) {
  ladder <- list(
    list(name = "bobyqa", opt = "bobyqa", ctrl = list(maxfun = 2e5)),
    list(name = "nloptwrap", opt = "nloptwrap", ctrl = list()),
    list(name = "Nelder_Mead", opt = "Nelder_Mead", ctrl = list(maxfun = 5e5))
  )
  results <- list()
  chosen <- NULL
  for (step in ladder) {
    t0 <- proc.time()[["elapsed"]]
    fit <- tryCatch({
      if (is_glmer) {
        suppressMessages(suppressWarnings(
          lme4::glmer(formula, data = data, family = binomial("logit"), nAGQ = 1L,
                      control = glmerControl(optimizer = step$opt, optCtrl = step$ctrl))
        ))
      } else {
        suppressMessages(suppressWarnings(
          lmerTest::lmer(formula, data = data, REML = TRUE,
                         control = lmerControl(optimizer = step$opt, optCtrl = step$ctrl))
        ))
      }
    }, error = function(e) structure(conditionMessage(e), class = "try-error"))
    dt <- proc.time()[["elapsed"]] - t0
    gate <- check_g_mm(fit, coef_name = coef_name, is_glmer = is_glmer)
    results[[step$name]] <- list(gate = gate, elapsed = dt)
    if (is.null(chosen) && gate$pass) {
      chosen <- list(optimizer = step$name, fit = fit, gate = gate, elapsed = dt)
      if (!force_all_opts) break
    }
  }
  list(chosen = chosen, all = results)
}

# Fast G-PATH logistic/OLS helpers
fit_glm_gpath <- function(formula, data) {
  warn_sep <- FALSE
  fit <- withCallingHandlers(
    glm(formula, data = data, family = binomial("logit"),
        control = glm.control(epsilon = 1e-8, maxit = 25L)),
    warning = function(w) {
      msg <- conditionMessage(w)
      if (grepl("fitted probabilities numerically 0 or 1", msg, fixed = TRUE)) {
        warn_sep <<- TRUE
      }
      invokeRestart("muffleWarning")
    }
  )
  if (!isTRUE(fit$converged)) {
    warn_sep <- FALSE
    fit <- withCallingHandlers(
      glm(formula, data = data, family = binomial("logit"),
          control = glm.control(epsilon = 1e-8, maxit = 100L)),
      warning = function(w) {
        msg <- conditionMessage(w)
        if (grepl("fitted probabilities numerically 0 or 1", msg, fixed = TRUE)) {
          warn_sep <<- TRUE
        }
        invokeRestart("muffleWarning")
      }
    )
  }
  cf <- coef(fit)
  ok <- isTRUE(fit$converged) && !warn_sep &&
    (fit$rank == length(cf)) && all(is.finite(cf))
  list(ok = ok, coef = cf, rank = fit$rank, p = length(cf),
       converged = fit$converged, warn_sep = warn_sep)
}

fit_lm_gpath <- function(formula, data, allow_aliased_between = FALSE) {
  fit <- lm(formula, data = data)
  cf <- coef(fit)
  if (allow_aliased_between) {
    # Drop terms aliased with intercept (recorded)
    aliased <- names(cf)[is.na(cf)]
    non_b_aliased <- setdiff(aliased, c("X_B", "M_B", "M1_B", "M2_B"))
    ok <- length(non_b_aliased) == 0L && all(is.finite(cf[!is.na(cf)]))
    return(list(ok = ok, coef = cf, aliased = aliased))
  }
  ok <- (fit$rank == length(cf)) && all(is.finite(cf))
  list(ok = ok, coef = cf, aliased = character(0))
}

# Main audit driver
timings <- list()
checks_status <- list()

cat("=== 1. Generating synthetic data (N1=24, N2=20) ===\n")
t0 <- proc.time()[["elapsed"]]
raw1 <- gen_exp(24L, 11L, 1L, seed = 20261L)
raw2 <- gen_exp(20L, 9L, 2L, seed = 20262L)
d1 <- prep_and_gate(raw1, 1L, 24L)
d2 <- prep_and_gate(raw2, 2L, 20L)
timings$data_prep_small <- proc.time()[["elapsed"]] - t0
cat(sprintf("Synthetic Exp1: %d rows (%d probes), Exp2: %d rows (%d probes). Gates PASS.\n",
            nrow(d1), sum(!is.na(d1$state)), nrow(d2), sum(!is.na(d2$state))))

# Prepare probe & anchor RT datasets
prep_views <- function(d) {
  probes <- d[!is.na(d$state), ]
  probes$mw <- as.integer(probes$state == 1L)
  probes$tf <- as.integer(probes$state == 2L)
  probes$ed <- as.integer(probes$state == 3L)
  probes$state_f <- factor(probes$state, levels = c(2L, 1L, 3L, 4L),
                           labels = c("TF", "MW", "ED", "MB"))
  rt_anchor <- d[d$is_go & !is.na(d$rt_ms) & d$rt_ms >= 100 & d$rt_ms <= 5000, ]
  list(all = d, probes = probes, rt_anchor = rt_anchor)
}
v1 <- prep_views(d1)
v2 <- prep_views(d2)
views <- list(e1 = v1, e2 = v2)

# Verify ALL THREE optimizers explicitly on both glmer and lmer (including F1 fallback formula!)
cat("\n=== 2. Testing G-MM 3-optimizer ladder & T1-01 primary + Fallback F1 ===\n")
t0 <- proc.time()[["elapsed"]]
opt_test_glmer <- fit_mm_ladder(mw ~ absent + (1 + absent | id_f) + (1 | order_f),
                                v1$probes, is_glmer = TRUE, force_all_opts = TRUE)
opt_test_lmer  <- fit_mm_ladder(rt_ms ~ absent + (1 + absent | id_f) + (1 | order_f),
                                v1$rt_anchor, is_glmer = FALSE, force_all_opts = TRUE)
opt_test_f1_glmer <- fit_mm_ladder(mw ~ absent + (1 | id_f) + (0 + absent_c | id_f) + (1 | order_f),
                                   v1$probes, is_glmer = TRUE, force_all_opts = TRUE)
opt_test_f1_lmer  <- fit_mm_ladder(rt_ms ~ absent + (1 | id_f) + (0 + absent_c | id_f) + (1 | order_f),
                                   v1$rt_anchor, is_glmer = FALSE, force_all_opts = TRUE)
for (nm in c("bobyqa", "nloptwrap", "Nelder_Mead")) {
  cat(sprintf("  %-11s | glmer T1-01: pass=%-5s (%.2fs) | lmer T1-01: pass=%-5s (%.2fs) | glmer F1: pass=%-5s (%.2fs) | lmer F1: pass=%-5s (%.2fs)\n",
              nm,
              opt_test_glmer$all[[nm]]$gate$pass, opt_test_glmer$all[[nm]]$elapsed,
              opt_test_lmer$all[[nm]]$gate$pass,  opt_test_lmer$all[[nm]]$elapsed,
              opt_test_f1_glmer$all[[nm]]$gate$pass, opt_test_f1_glmer$all[[nm]]$elapsed,
              opt_test_f1_lmer$all[[nm]]$gate$pass,  opt_test_f1_lmer$all[[nm]]$elapsed))
  if (!opt_test_glmer$all[[nm]]$gate$pass) cat("    glmer T1-01 reason:", opt_test_glmer$all[[nm]]$gate$reason, "\n")
  if (!opt_test_lmer$all[[nm]]$gate$pass)  cat("    lmer T1-01 reason:",  opt_test_lmer$all[[nm]]$gate$reason, "\n")
  if (!opt_test_f1_glmer$all[[nm]]$gate$pass) cat("    glmer F1 reason:", opt_test_f1_glmer$all[[nm]]$gate$reason, "\n")
  if (!opt_test_f1_lmer$all[[nm]]$gate$pass)  cat("    lmer F1 reason:",  opt_test_f1_lmer$all[[nm]]$gate$reason, "\n")
}
timings$optimizer_ladder_test <- proc.time()[["elapsed"]] - t0

# Run full T1-01 (12 cells + anchor + F1 fallback + LOO jackknife incl. 2 C2 qualifier cells)
cat("\n=== 3. Running T1-01 (12 cells + anchor + F1 + LOO jackknife) ===\n")
t0 <- proc.time()[["elapsed"]]
t1_01_res <- list()
for (ex in c("e1", "e2")) {
  vw <- views[[ex]]
  specs <- list(
    mw = list(f = mw ~ absent, data = vw$probes, bin = TRUE),
    tf = list(f = tf ~ absent, data = vw$probes, bin = TRUE),
    ed = list(f = ed ~ absent, data = vw$probes, bin = TRUE),
    rt = list(f = rt_ms ~ absent, data = vw$rt_anchor, bin = FALSE),
    mood = list(f = mood ~ absent, data = vw$probes, bin = FALSE),
    arousal = list(f = arousal ~ absent, data = vw$probes, bin = FALSE)
  )
  for (nm in names(specs)) {
    sp <- specs[[nm]]
    f_anc <- update(sp$f, . ~ . + (1 | id_f) + (1 | order_f))
    f_slp <- update(sp$f, . ~ . + (1 + absent | id_f) + (1 | order_f))
    r_anc <- fit_mm_ladder(f_anc, sp$data, is_glmer = sp$bin)
    r_slp <- fit_mm_ladder(f_slp, sp$data, is_glmer = sp$bin)
    stopifnot(!is.null(r_anc$chosen), !is.null(r_slp$chosen))
    t1_01_res[[paste0(ex, "_", nm)]] <- list(
      anc_opt = r_anc$chosen$optimizer, anc_est = r_anc$chosen$gate$est,
      slp_opt = r_slp$chosen$optimizer, slp_est = r_slp$chosen$gate$est,
      slp_sing = r_slp$chosen$gate$singular
    )
  }
  # C2 qualifier arousal ~ state + (1 | ID)
  r_qual <- fit_mm_ladder(arousal ~ state_f + (1 | id_f), vw$probes, is_glmer = FALSE, coef_name = "state_fED")
  stopifnot(!is.null(r_qual$chosen))
}
timings$t1_01_main_small <- proc.time()[["elapsed"]] - t0

# LOO jackknife cross-check (run all N participants on one binary + one Gaussian + qualifier cell in Exp1 to time accurately)
t0 <- proc.time()[["elapsed"]]
ids1 <- unique(v1$probes$id)
jk_mw <- vapply(ids1, function(drop_id) {
  r <- fit_mm_ladder(mw ~ absent + (1 | id_f) + (1 | order_f),
                     v1$probes[v1$probes$id != drop_id, ], is_glmer = TRUE)
  r$chosen$gate$est
}, numeric(1))
t_jk_bin <- proc.time()[["elapsed"]] - t0

t0 <- proc.time()[["elapsed"]]
jk_rt <- vapply(ids1, function(drop_id) {
  r <- fit_mm_ladder(rt_ms ~ absent + (1 | id_f) + (1 | order_f),
                     v1$rt_anchor[v1$rt_anchor$id != drop_id, ], is_glmer = FALSE)
  r$chosen$gate$est
}, numeric(1))
t_jk_rt <- proc.time()[["elapsed"]] - t0

t0 <- proc.time()[["elapsed"]]
jk_qual <- vapply(ids1, function(drop_id) {
  r <- fit_mm_ladder(arousal ~ state_f + (1 | id_f),
                     v1$probes[v1$probes$id != drop_id, ], is_glmer = FALSE, coef_name = "state_fED")
  r$chosen$gate$est
}, numeric(1))
t_jk_qual <- proc.time()[["elapsed"]] - t0

jk_se <- function(b) sqrt((length(b) - 1) / length(b) * sum((b - mean(b))^2))
cat(sprintf("T1-01 main 12 cells + 2 qualifiers: %.2fs | LOO JK (N=24): bin=%.2fs (SE=%.4f), rt=%.2fs (SE=%.2f), qual=%.2fs (SE=%.4f)\n",
            timings$t1_01_main_small, t_jk_bin, jk_se(jk_mw), t_jk_rt, jk_se(jk_rt), t_jk_qual, jk_se(jk_qual)))
timings$t1_01_jk_sample_small <- t_jk_bin + t_jk_rt + t_jk_qual

# Run T1-02 (12 cells + within-sequence descriptive + slope+period descriptive)
cat("\n=== 4. Running T1-02 (12 cells + descriptive outputs) ===\n")
t0 <- proc.time()[["elapsed"]]
for (ex in c("e1", "e2")) {
  vw <- views[[ex]]
  specs <- list(
    mw = list(f = mw ~ absent + period_c, data = vw$probes, bin = TRUE),
    tf = list(f = tf ~ absent + period_c, data = vw$probes, bin = TRUE),
    ed = list(f = ed ~ absent + period_c, data = vw$probes, bin = TRUE),
    rt = list(f = rt_ms ~ absent + period_c, data = vw$rt_anchor, bin = FALSE),
    mood = list(f = mood ~ absent + period_c, data = vw$probes, bin = FALSE),
    arousal = list(f = arousal ~ absent + period_c, data = vw$probes, bin = FALSE)
  )
  for (nm in names(specs)) {
    sp <- specs[[nm]]
    r_per <- fit_mm_ladder(update(sp$f, . ~ . + (1 | id_f) + (1 | order_f)), sp$data, is_glmer = sp$bin)
    r_both <- fit_mm_ladder(update(sp$f, . ~ . + (1 + absent | id_f) + (1 | order_f)), sp$data, is_glmer = sp$bin)
    stopifnot(!is.null(r_per$chosen), !is.null(r_both$chosen))
    # Within-sequence anchor model: NOTE within a single sequence, (1 | order_f) has 1 level!
    # Check whether anchor model within a sequence group drops (1 | order_f)!
    for (sq in c(TRUE, FALSE)) {
      sub <- sp$data[sp$data$order == sq, ]
      f_sq <- update(sp$f, . ~ absent + (1 | id_f))
      r_sq <- fit_mm_ladder(f_sq, sub, is_glmer = sp$bin)
      stopifnot(!is.null(r_sq$chosen))
    }
  }
}
timings$t1_02_small <- proc.time()[["elapsed"]] - t0
cat(sprintf("T1-02 (12 primary + 12 slope+period + 24 within-sequence): %.2fs\n", timings$t1_02_small))

# Test T1-02 within-sequence literal "(1 | order_f)" failure check!
cat("  Checking literal anchor `(1 | order)` inside single sequence group: ")
err_seq <- tryCatch(
  lmerTest::lmer(mood ~ absent + (1 | id_f) + (1 | order_f), data = v1$probes[v1$probes$order == TRUE, ]),
  error = function(e) conditionMessage(e)
)
cat(if (is.character(err_seq)) paste("ERRORS as expected:", err_seq, "\n") else "ran without error\n")

# Path subsets & bootstrap helper
make_path_subsets <- function(vw) {
  pr <- vw$probes
  mwtf <- pr[pr$state %in% c(1L, 2L), ]
  mwtf$Y <- as.integer(mwtf$state == 2L)
  mwed <- pr[pr$state %in% c(1L, 3L), ]
  mwed$Y <- as.integer(mwed$state == 3L)
  rt <- pr[pr$is_go & !is.na(pr$rt_ms) & pr$rt_ms >= 100 & pr$rt_ms <= 5000, ]
  rt$Y <- rt$rt_ms
  list(mwtf = mwtf, mwed = mwed, rt = rt)
}

# Test RNG & bootstrap draw generation (b.0 exact specification)
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
draw_participants <- function(ids, B, seed) {
  RNGkind("Mersenne-Twister", "Inversion", "Rejection")
  set.seed(seed)
  ids_sorted <- sort(unique(ids))
  matrix(sample(ids_sorted, length(ids_sorted) * B, replace = TRUE), nrow = B)
}
draw_rows <- function(n, B, seed) {
  RNGkind("Mersenne-Twister", "Inversion", "Rejection")
  set.seed(seed)
  matrix(sample.int(n, n * B, replace = TRUE), nrow = B)
}

# Fit one path dataset (anchor / T1-03)
eval_t1_03_once <- function(df, is_bin) {
  # Simple mood & arousal + Serial MA & AM
  m_mood <- fit_lm_gpath(mood ~ X, df)
  m_ar   <- fit_lm_gpath(arousal ~ X, df)
  d_ma   <- fit_lm_gpath(arousal ~ X + mood, df)
  d_am   <- fit_lm_gpath(mood ~ X + arousal, df)
  if (is_bin) {
    y_mood <- fit_glm_gpath(Y ~ X + mood, df)
    y_ar   <- fit_glm_gpath(Y ~ X + arousal, df)
    y_both <- fit_glm_gpath(Y ~ X + mood + arousal, df)
  } else {
    y_mood <- fit_lm_gpath(Y ~ X + mood, df)
    y_ar   <- fit_lm_gpath(Y ~ X + arousal, df)
    y_both <- fit_lm_gpath(Y ~ X + mood + arousal, df)
  }
  ok_mood <- m_mood$ok && y_mood$ok
  ok_ar   <- m_ar$ok && y_ar$ok
  ok_ma   <- m_mood$ok && d_ma$ok && y_both$ok
  ok_am   <- m_ar$ok && d_am$ok && y_both$ok
  c(
    mood = if (ok_mood) unname(m_mood$coef["X"] * y_mood$coef["mood"]) else NA_real_,
    arousal = if (ok_ar) unname(m_ar$coef["X"] * y_ar$coef["arousal"]) else NA_real_,
    ser_ma = if (ok_ma) unname(m_mood$coef["X"] * d_ma$coef["mood"] * y_both$coef["arousal"]) else NA_real_,
    ser_am = if (ok_am) unname(m_ar$coef["X"] * d_am$coef["arousal"] * y_both$coef["mood"]) else NA_real_
  )
}

# Fit T1-04 once (within/between decomposition inside analysed rows)
eval_t1_04_once <- function(df, is_bin, allow_aliased_between = TRUE) {
  # Note: if participant drawn twice, group by id gives identical participant mean!
  g_x <- ave(df$X, df$id)
  g_m <- ave(df$mood, df$id)
  g_a <- ave(df$arousal, df$id)
  df$X_B <- g_x; df$X_W <- df$X - g_x
  df$M_B <- g_m; df$M_W <- df$mood - g_m
  df$A_B <- g_a; df$A_W <- df$arousal - g_a

  # Check whether X_B is constant (aliased with intercept)
  xb_const <- (sd(df$X_B) == 0)

  m_mood <- fit_lm_gpath(mood ~ X_W + X_B, df, allow_aliased_between = allow_aliased_between)
  m_ar   <- fit_lm_gpath(arousal ~ X_W + X_B, df, allow_aliased_between = allow_aliased_between)
  d_ma   <- fit_lm_gpath(arousal ~ X_W + X_B + M_W + M_B, df, allow_aliased_between = allow_aliased_between)
  if (is_bin) {
    # Note: drop aliased X_B if constant so glm stays full rank!
    f_ym <- if (xb_const) Y ~ X_W + M_W + M_B else Y ~ X_W + X_B + M_W + M_B
    f_ya <- if (xb_const) Y ~ X_W + A_W + A_B else Y ~ X_W + X_B + A_W + A_B
    f_yb <- if (xb_const) Y ~ X_W + M_W + M_B + A_W + A_B else Y ~ X_W + X_B + M_W + M_B + A_W + A_B
    y_mood <- fit_glm_gpath(f_ym, df)
    y_ar   <- fit_glm_gpath(f_ya, df)
    y_both <- fit_glm_gpath(f_yb, df)
  } else {
    y_mood <- fit_lm_gpath(Y ~ X_W + X_B + M_W + M_B, df, allow_aliased_between = allow_aliased_between)
    y_ar   <- fit_lm_gpath(Y ~ X_W + X_B + A_W + A_B, df, allow_aliased_between = allow_aliased_between)
    y_both <- fit_lm_gpath(Y ~ X_W + X_B + M_W + M_B + A_W + A_B, df, allow_aliased_between = allow_aliased_between)
  }
  ok_mood <- m_mood$ok && y_mood$ok
  ok_ar   <- m_ar$ok && y_ar$ok
  ok_ma   <- m_mood$ok && d_ma$ok && y_both$ok
  c(
    mood = if (ok_mood) unname(m_mood$coef["X_W"] * y_mood$coef["M_W"]) else NA_real_,
    arousal = if (ok_ar) unname(m_ar$coef["X_W"] * y_ar$coef["A_W"]) else NA_real_,
    ser_ma = if (ok_ma) unname(m_mood$coef["X_W"] * d_ma$coef["M_W"] * y_both$coef["A_W"]) else NA_real_
  )
}

# Sparse-level merging for T1-09
merge_sparse_levels <- function(m_vec, y_vec, is_bin) {
  lvls <- sort(unique(m_vec))
  map <- setNames(lvls, lvls)
  cur <- m_vec
  merges <- character(0)
  repeat {
    u <- sort(unique(cur))
    if (length(u) <= 2L) break
    sparse <- vapply(u, function(lv) {
      idx <- cur == lv
      if (sum(idx) < 50L) return(TRUE)
      if (is_bin && (sum(y_vec[idx] == 0L) < 10L || sum(y_vec[idx] == 1L) < 10L)) return(TRUE)
      FALSE
    }, logical(1))
    if (!any(sparse)) break
    # Merge most extreme sparse level towards middle (3)
    sp_u <- u[sparse]
    # Pick furthest from 3
    pick <- sp_u[which.max(abs(sp_u - 3))]
    pos <- match(pick, u)
    if (pick < 3) {
      target <- u[pos + 1L]
    } else if (pick > 3) {
      target <- u[pos - 1L]
    } else {
      # Edge case: pick == 3 (midpoint itself sparse)
      target <- if (pos < length(u)) u[pos + 1L] else u[pos - 1L]
    }
    merges <- c(merges, paste0(pick, "->", target))
    cur[cur == pick] <- target
    map[map == pick] <- target
  }
  list(merged = cur, map = map, merges = merges, levels = sort(unique(cur)))
}

eval_t1_09_once <- function(df, m_col, lvls, map, is_bin) {
  m_mapped <- unname(map[as.character(df[[m_col]])])
  df$M_cat <- factor(m_mapped, levels = lvls)
  # a_k = P(M_cat == k | X=1) - P(M_cat == k | X=0) via OLS of indicator on X
  if (length(unique(df$X)) < 2L) return(NA_real_)
  a_k <- vapply(lvls, function(lv) {
    ind <- as.numeric(m_mapped == lv)
    mean(ind[df$X == 1]) - mean(ind[df$X == 0])
  }, numeric(1))
  if (is_bin) {
    fit <- fit_glm_gpath(Y ~ X + M_cat, df)
  } else {
    fit <- fit_lm_gpath(Y ~ X + M_cat, df)
  }
  if (!fit$ok) return(NA_real_)
  b_k <- c(0, unname(fit$coef[paste0("M_cat", lvls[-1L])]))
  sum(a_k * b_k)
}

# Run T1-03, T1-04, T1-09 with B_small = 100 participant draws (and row draws for anchor)
cat("\n=== 5. Running Anchor paths, T1-03, T1-04, T1-09 (B=100 synthetic draws) ===\n")
B_syn <- 100L
subs1 <- make_path_subsets(v1)
subs2 <- make_path_subsets(v2)
pdraws1 <- draw_participants(v1$probes$id, B_syn, 20260601L)
pdraws2 <- draw_participants(v2$probes$id, B_syn, 20260602L)

# Test balanced X_B edge case in T1-04 explicitly!
cat("  Testing T1-04 balanced X_B edge case (all participants 30/30): ")
bal_df <- v1$probes
bal_df$Y <- bal_df$arousal + rnorm(nrow(bal_df))
bal_strict <- fit_lm_gpath(mood ~ X_W + X_B, transform(bal_df, X_B = ave(X, id), X_W = X - ave(X, id)), allow_aliased_between = FALSE)
bal_pivot  <- fit_lm_gpath(mood ~ X_W + X_B, transform(bal_df, X_B = ave(X, id), X_W = X - ave(X, id)), allow_aliased_between = TRUE)
cat(sprintf("strict_full_rank_ok=%s, pivoted_ok=%s (aliased=%s)\n",
            bal_strict$ok, bal_pivot$ok, paste(bal_pivot$aliased, collapse = ",")))

# Test T1-09 exact reference-level invariance and linearity identity!
cat("  Testing T1-09 reference-level invariance & linearity identity: ")
tmp9 <- subs1$rt
tmp9$Y_lin <- 500 - 10 * tmp9$X - 20 * tmp9$mood + rnorm(nrow(tmp9), 0, 5)
m9_lin <- lm(mood ~ X, tmp9)$coef["X"] * lm(Y_lin ~ X + mood, tmp9)$coef["mood"]
# Exact linear b_k:
lvls5 <- 1:5
a_k_test <- vapply(lvls5, function(lv) mean((tmp9$mood == lv)[tmp9$X == 1]) - mean((tmp9$mood == lv)[tmp9$X == 0]), numeric(1))
b_ref1 <- c(0, coef(lm(Y_lin ~ X + factor(mood, levels = 1:5), tmp9))[3:6])
b_ref3 <- c(0, coef(lm(Y_lin ~ X + factor(mood, levels = c(3,1,2,4,5)), tmp9))[3:6])
ie_ref1 <- sum(a_k_test * b_ref1)
ie_ref3 <- sum(a_k_test[c(3,1,2,4,5)] * b_ref3)
# Exact linearity check:
b_exact_lin <- -20 * (lvls5 - 1)
ie_exact_lin <- sum(a_k_test * b_exact_lin)
a_lin <- coef(lm(mood ~ X, tmp9))["X"]
cat(sprintf("ref_invariance_diff=%.2e, linearity_diff=%.2e\n",
            abs(ie_ref1 - ie_ref3), abs(ie_exact_lin - (-20 * a_lin))))

# Helper to resample by participant IDs fast
split_by_id <- function(df) split(seq_len(nrow(df)), df$id)

run_boot_suite <- function(subs, pdraws, rseeds) {
  t_anc <- 0; t_03 <- 0; t_04 <- 0; t_09 <- 0
  B <- nrow(pdraws)
  out_stats <- list()
  for (oi in seq_along(names(subs))) {
    onm <- names(subs)[oi]
    df <- subs[[onm]]
    is_bin <- (onm != "rt")
    idx_map <- split_by_id(df)
    rdraws <- draw_rows(nrow(df), B, rseeds[oi])

    # Full-sample fits
    fs03 <- eval_t1_03_once(df, is_bin)
    fs04 <- eval_t1_04_once(df, is_bin)
    mg_m <- merge_sparse_levels(df$mood, df$Y, is_bin)
    mg_a <- merge_sparse_levels(df$arousal, df$Y, is_bin)
    fs09_m <- eval_t1_09_once(df, "mood", mg_m$levels, mg_m$map, is_bin)
    fs09_a <- eval_t1_09_once(df, "arousal", mg_a$levels, mg_a$map, is_bin)

    # Row bootstrap (Anchor)
    t0 <- proc.time()[["elapsed"]]
    m_anc <- matrix(NA_real_, B, 4L)
    for (b in seq_len(B)) {
      m_anc[b, ] <- eval_t1_03_once(df[rdraws[b, ], , drop = FALSE], is_bin)
    }
    t_anc <- t_anc + (proc.time()[["elapsed"]] - t0)

    # Participant bootstrap (T1-03)
    t0 <- proc.time()[["elapsed"]]
    m_03 <- matrix(NA_real_, B, 4L)
    for (b in seq_len(B)) {
      ids_b <- as.character(pdraws[b, ])
      row_idx <- unlist(idx_map[ids_b], use.names = FALSE)
      m_03[b, ] <- eval_t1_03_once(df[row_idx, , drop = FALSE], is_bin)
    }
    t_03 <- t_03 + (proc.time()[["elapsed"]] - t0)

    # Participant bootstrap (T1-04)
    t0 <- proc.time()[["elapsed"]]
    m_04 <- matrix(NA_real_, B, 3L)
    for (b in seq_len(B)) {
      ids_b <- as.character(pdraws[b, ])
      row_idx <- unlist(idx_map[ids_b], use.names = FALSE)
      m_04[b, ] <- eval_t1_04_once(df[row_idx, , drop = FALSE], is_bin)
    }
    t_04 <- t_04 + (proc.time()[["elapsed"]] - t0)

    # Participant bootstrap (T1-09)
    t0 <- proc.time()[["elapsed"]]
    m_09 <- matrix(NA_real_, B, 2L)
    for (b in seq_len(B)) {
      ids_b <- as.character(pdraws[b, ])
      row_idx <- unlist(idx_map[ids_b], use.names = FALSE)
      sub_b <- df[row_idx, , drop = FALSE]
      m_09[b, 1L] <- eval_t1_09_once(sub_b, "mood", mg_m$levels, mg_m$map, is_bin)
      m_09[b, 2L] <- eval_t1_09_once(sub_b, "arousal", mg_a$levels, mg_a$map, is_bin)
    }
    t_09 <- t_09 + (proc.time()[["elapsed"]] - t0)

    out_stats[[onm]] <- list(
      invalid_anc = colSums(is.na(m_anc)),
      invalid_03  = colSums(is.na(m_03)),
      invalid_04  = colSums(is.na(m_04)),
      invalid_09  = colSums(is.na(m_09)),
      merges_mood = mg_m$merges,
      merges_arousal = mg_a$merges
    )
  }
  list(t_anc = t_anc, t_03 = t_03, t_04 = t_04, t_09 = t_09, stats = out_stats)
}

b1 <- run_boot_suite(subs1, pdraws1, c(20260611L, 20260612L, 20260613L))
b2 <- run_boot_suite(subs2, pdraws2, c(20260621L, 20260622L, 20260623L))
timings$anchor_paths_B100_small <- b1$t_anc + b2$t_anc
timings$t1_03_B100_small <- b1$t_03 + b2$t_03
timings$t1_04_B100_small <- b1$t_04 + b2$t_04
timings$t1_09_B100_small <- b1$t_09 + b2$t_09
cat(sprintf("  B=100 small wall times: Anchor=%.2fs, T1-03=%.2fs, T1-04=%.2fs, T1-09=%.2fs\n",
            timings$anchor_paths_B100_small, timings$t1_03_B100_small,
            timings$t1_04_B100_small, timings$t1_09_B100_small))
cat("  Invalid draws (Exp1 mwed): anc=", paste(b1$stats$mwed$invalid_anc, collapse="/"),
    " T1-03=", paste(b1$stats$mwed$invalid_03, collapse="/"),
    " T1-04=", paste(b1$stats$mwed$invalid_04, collapse="/"),
    " T1-09=", paste(b1$stats$mwed$invalid_09, collapse="/"), "\n")

# Run T1-05 (Families b and c; Family a is already computed from T1-03/T1-04 draws!)
cat("\n=== 6. Running T1-05 (lagged families b & c, B=100 synthetic draws) ===\n")
build_lag_pairs <- function(vw) {
  pr <- vw$probes |> arrange(id, period, block, trial)
  # Person all-probe means
  pr <- pr |> group_by(id) |> mutate(
    mood_w = mood - mean(mood),
    ar_w   = arousal - mean(arousal)
  ) |> ungroup()
  pr$valid_rt <- ifelse(pr$is_go & !is.na(pr$rt_ms) & pr$rt_ms >= 100 & pr$rt_ms <= 5000, pr$rt_ms, NA_real_)
  # Within-block consecutive pairs (k-1, k)
  pr <- pr |> group_by(id, period, block) |> mutate(
    mood_w_lag = lag(mood_w),
    ar_w_lag   = lag(ar_w),
    state_lag  = lag(state),
    rt_lag     = lag(valid_rt)
  ) |> ungroup()
  pairs <- pr[!is.na(pr$mood_w_lag), ]
  pairs$state_lag_f <- factor(pairs$state_lag, levels = 1:4)
  pairs
}

eval_t1_05_bc_once <- function(pairs) {
  # Family (b): within-SD standardised cross-lag
  sd_m <- sd(pairs$mood_w)
  sd_a <- sd(pairs$ar_w)
  pairs$mz <- pairs$mood_w / sd_m; pairs$mz_lag <- pairs$mood_w_lag / sd_m
  pairs$az <- pairs$ar_w / sd_a;   pairs$az_lag <- pairs$ar_w_lag / sd_a
  cl_ma <- fit_lm_gpath(az ~ az_lag + mz_lag + X + period_c, pairs)
  cl_am <- fit_lm_gpath(mz ~ mz_lag + az_lag + X + period_c, pairs)
  delta_cl <- if (cl_ma$ok && cl_am$ok) unname(cl_ma$coef["mz_lag"] - cl_am$coef["az_lag"]) else NA_real_

  # Family (c): forward & reverse for {mood, arousal} x {mwtf, mwed, rt}
  inv_c <- 0L
  # Forward mwtf
  p_mwtf <- pairs[pairs$state %in% c(1L, 2L), ]; p_mwtf$Y <- as.integer(p_mwtf$state == 2L)
  f_m_mwtf <- fit_glm_gpath(Y ~ mood_w_lag + state_lag_f + X + period_c, p_mwtf)
  f_a_mwtf <- fit_glm_gpath(Y ~ ar_w_lag   + state_lag_f + X + period_c, p_mwtf)
  # Forward mwed
  p_mwed <- pairs[pairs$state %in% c(1L, 3L), ]; p_mwed$Y <- as.integer(p_mwed$state == 3L)
  f_m_mwed <- fit_glm_gpath(Y ~ mood_w_lag + state_lag_f + X + period_c, p_mwed)
  f_a_mwed <- fit_glm_gpath(Y ~ ar_w_lag   + state_lag_f + X + period_c, p_mwed)
  # Forward rt
  p_rt <- pairs[!is.na(pairs$valid_rt) & !is.na(pairs$rt_lag), ]
  f_m_rt <- fit_lm_gpath(valid_rt ~ mood_w_lag + rt_lag + X + period_c, p_rt)
  f_a_rt <- fit_lm_gpath(valid_rt ~ ar_w_lag   + rt_lag + X + period_c, p_rt)

  # Reverse mwtf, mwed, rt (probe k-1 in outcome's rows)
  r_mwtf <- pairs[pairs$state_lag %in% c(1L, 2L), ]; r_mwtf$Y_lag <- as.integer(r_mwtf$state_lag == 2L)
  rev_m_mwtf <- fit_lm_gpath(mood_w ~ Y_lag + mood_w_lag + X + period_c, r_mwtf)
  rev_a_mwtf <- fit_lm_gpath(ar_w   ~ Y_lag + ar_w_lag   + X + period_c, r_mwtf)

  r_mwed <- pairs[pairs$state_lag %in% c(1L, 3L), ]; r_mwed$Y_lag <- as.integer(r_mwed$state_lag == 3L)
  rev_m_mwed <- fit_lm_gpath(mood_w ~ Y_lag + mood_w_lag + X + period_c, r_mwed)
  rev_a_mwed <- fit_lm_gpath(ar_w   ~ Y_lag + ar_w_lag   + X + period_c, r_mwed)

  r_rt <- pairs[!is.na(pairs$rt_lag), ]
  rev_m_rt <- fit_lm_gpath(mood_w ~ rt_lag + mood_w_lag + X + period_c, r_rt)
  rev_a_rt <- fit_lm_gpath(ar_w   ~ rt_lag + ar_w_lag   + X + period_c, r_rt)

  oks <- c(cl_ma$ok && cl_am$ok, f_m_mwtf$ok, f_a_mwtf$ok, f_m_mwed$ok, f_a_mwed$ok,
           f_m_rt$ok, f_a_rt$ok, rev_m_mwtf$ok, rev_a_mwtf$ok, rev_m_mwed$ok, rev_a_mwed$ok,
           rev_m_rt$ok, rev_a_rt$ok)
  c(delta_cl = delta_cl, n_fail = sum(!oks))
}

t0 <- proc.time()[["elapsed"]]
pairs1 <- build_lag_pairs(v1)
pairs2 <- build_lag_pairs(v2)
idx_p1 <- split_by_id(pairs1)
idx_p2 <- split_by_id(pairs2)
fail_05_e1 <- 0L; fail_05_e2 <- 0L
for (b in seq_len(B_syn)) {
  r1 <- eval_t1_05_bc_once(pairs1[unlist(idx_p1[as.character(pdraws1[b, ])], use.names = FALSE), , drop = FALSE])
  r2 <- eval_t1_05_bc_once(pairs2[unlist(idx_p2[as.character(pdraws2[b, ])], use.names = FALSE), , drop = FALSE])
  fail_05_e1 <- fail_05_e1 + as.integer(r1["n_fail"] > 0)
  fail_05_e2 <- fail_05_e2 + as.integer(r2["n_fail"] > 0)
}
timings$t1_05_bc_B100_small <- proc.time()[["elapsed"]] - t0
cat(sprintf("  T1-05 (b,c) B=100 small: %.2fs | draws with any invalid fit: Exp1=%d/%d, Exp2=%d/%d\n",
            timings$t1_05_bc_B100_small, fail_05_e1, B_syn, fail_05_e2, B_syn))

# Run T1-06 (6 cells x 2 experiments + exact monotone ms transforms + tabulations)
cat("\n=== 7. Running T1-06 (12 RT cells + transforms + tabulations) ===\n")
t0 <- proc.time()[["elapsed"]]
for (ex in c("e1", "e2")) {
  vw <- views[[ex]]
  d <- vw$all
  rt0 <- vw$rt_anchor
  G0 <- exp(mean(log(rt0$rt_ms[rt0$absent == 1])))
  H0 <- 1000 / mean(1000 / rt0$rt_ms[rt0$absent == 1])

  # 6 cells
  c_cap  <- d[d$is_go & !is.na(d$rt_ms) & d$rt_ms >= 100, ]; c_cap$y <- pmin(c_cap$rt_ms, 5000)
  c_3000 <- d[d$is_go & !is.na(d$rt_ms) & d$rt_ms >= 100 & d$rt_ms <= 3000, ]; c_3000$y <- c_3000$rt_ms
  c_2000 <- d[d$is_go & !is.na(d$rt_ms) & d$rt_ms >= 100 & d$rt_ms <= 2000, ]; c_2000$y <- c_2000$rt_ms
  c_log  <- rt0; c_log$y <- log(c_log$rt_ms)
  c_spd  <- rt0; c_spd$y <- 1000 / c_spd$rt_ms
  c_all  <- d[!is.na(d$rt_ms) & d$rt_ms >= 100 & d$rt_ms <= 5000, ]; c_all$y <- c_all$rt_ms

  cells6 <- list(cap5000 = c_cap, cut3000 = c_3000, cut2000 = c_2000, log = c_log, speed = c_spd, allresp = c_all)
  for (cnm in names(cells6)) {
    cd <- cells6[[cnm]]
    # Coverage gate: every participant keeps >= 1 retained go trial in each period
    cov_ok <- cd |> filter(is_go) |> group_by(id, period) |> summarise(n = n(), .groups = "drop")
    stopifnot(nrow(cov_ok) == 2L * length(unique(d$id)), all(cov_ok$n >= 1L))
    fit <- fit_mm_ladder(y ~ absent + (1 | id_f) + (1 | order_f), cd, is_glmer = FALSE)
    stopifnot(!is.null(fit$chosen))
    g <- fit$chosen$gate
    tcrit <- qt(0.975, df = g$df)
    if (cnm == "log") {
      th <- g$est; ci <- c(th - tcrit * g$se, th + tcrit * g$se)
      ms_est <- G0 * (1 - exp(-th)); ms_ci <- G0 * (1 - exp(-ci))
      stopifnot(ms_ci[1] <= ms_est && ms_est <= ms_ci[2])
    } else if (cnm == "speed") {
      # Oriented coefficient for speed = -absent (higher speed with music = positive)
      th <- -g$est; ci <- c(th - tcrit * g$se, th + tcrit * g$se)
      ms_est <- H0 - 1000 / (1000 / H0 + th); ms_ci <- H0 - 1000 / (1000 / H0 + ci)
      stopifnot(ms_ci[1] <= ms_est && ms_est <= ms_ci[2])
    }
  }
}
timings$t1_06_small <- proc.time()[["elapsed"]] - t0
cat(sprintf("  T1-06 (12 cells + monotone ms transforms): %.2fs\n", timings$t1_06_small))

# Run T1-07 (Joint ED x alertness <= k, k=1..5, Bonferroni 1 - .05/10)
cat("\n=== 8. Running T1-07 (joint ED x alertness, k=1..5) ===\n")
t0 <- proc.time()[["elapsed"]]
for (ex in c("e1", "e2")) {
  pr <- views[[ex]]$probes
  N <- length(unique(pr$id))
  tcrit <- qt(1 - (0.05 / 10) / 2, df = N - 1L)
  cum_means <- numeric(5L)
  for (k in 1:5) {
    pr$ind <- as.numeric(pr$state == 3L & pr$arousal <= k)
    pp <- pr |> group_by(id, music_present) |> summarise(prop = mean(ind), .groups = "drop") |>
      pivot_wider(names_from = music_present, values_from = prop) |>
      mutate(diff = `TRUE` - `FALSE`)
    cum_means[k] <- mean(pp$diff)
    s <- sd(pp$diff)
    ci <- cum_means[k] + c(-1, 1) * tcrit * (s / sqrt(N))
  }
  disjoint <- diff(c(0, cum_means))
  stopifnot(abs(sum(disjoint) - cum_means[5L]) < 1e-12)
}
timings$t1_07_small <- proc.time()[["elapsed"]] - t0
cat(sprintf("  T1-07 (10 cutpoints + disjoint sum check): %.3fs\n", timings$t1_07_small))

# Run T1-08 (First-period between-participant Welch t + crossover paired t)
cat("\n=== 9. Running T1-08 (12 first-period Welch t + crossover paired t) ===\n")
t0 <- proc.time()[["elapsed"]]
for (ex in c("e1", "e2")) {
  vw <- views[[ex]]
  p_sum <- vw$probes |> group_by(id, period, music_present) |> summarise(
    mw = mean(mw), tf = mean(tf), ed = mean(ed),
    mood = mean(mood), arousal = mean(arousal), .groups = "drop"
  )
  rt_sum <- vw$rt_anchor |> group_by(id, period, music_present) |> summarise(
    rt = mean(rt_ms), .groups = "drop"
  )
  both <- left_join(p_sum, rt_sum, by = c("id", "period", "music_present"))
  p1 <- both[both$period == 1L, ]
  for (col in c("mw", "tf", "ed", "rt", "mood", "arousal")) {
    g_m <- p1[[col]][p1$music_present]
    g_a <- p1[[col]][!p1$music_present]
    stopifnot(length(g_m) > 0L, length(g_a) > 0L, sd(g_m) > 0, sd(g_a) > 0)
    wt <- t.test(g_m, g_a, var.equal = FALSE)
    # Crossover paired-t on participant scale
    w_pair <- both |> select(id, music_present, val = all_of(col)) |>
      pivot_wider(names_from = music_present, values_from = val)
    pt <- t.test(w_pair$`TRUE`, w_pair$`FALSE`, paired = TRUE)
    stopifnot(all(is.finite(wt$conf.int)), all(is.finite(pt$conf.int)))
  }
}
timings$t1_08_small <- proc.time()[["elapsed"]] - t0
cat(sprintf("  T1-08 (12 Welch t + 12 paired t): %.3fs\n", timings$t1_08_small))

# === 10. Full-size empirical timing benchmark (N1=106, N2=77) for accurate host projections ===
cat("\n=== 10. Full-size empirical benchmark (N1=106 [51/55], N2=77 [38/39]) ===\n")
t0 <- proc.time()[["elapsed"]]
f1 <- prep_and_gate(gen_exp(106L, 51L, 1L, seed = 9001L), 1L, 106L)
f2 <- prep_and_gate(gen_exp(77L,  38L, 2L, seed = 9002L), 2L, 77L)
fv1 <- prep_views(f1)
fv2 <- prep_views(f2)
cat(sprintf("  Generated full-size synthetic data (36,040 & 26,180 rows) in %.2fs\n", proc.time()[["elapsed"]] - t0))

# Time representative full-size mixed-model fits (anchor, T1-01 primary, T1-01 F1, T1-02, T1-06)
bench_mm <- function(vw, label) {
  t_anc_bin <- fit_mm_ladder(mw ~ absent + (1 | id_f) + (1 | order_f), vw$probes, TRUE)$chosen$elapsed
  t_anc_rt  <- fit_mm_ladder(rt_ms ~ absent + (1 | id_f) + (1 | order_f), vw$rt_anchor, FALSE)$chosen$elapsed
  t_anc_rat <- fit_mm_ladder(mood ~ absent + (1 | id_f) + (1 | order_f), vw$probes, FALSE)$chosen$elapsed
  t_anc_q   <- fit_mm_ladder(arousal ~ state_f + (1 | id_f), vw$probes, FALSE, coef_name = "state_fED")$chosen$elapsed
  t_slp_bin <- fit_mm_ladder(mw ~ absent + (1 + absent | id_f) + (1 | order_f), vw$probes, TRUE)$chosen$elapsed
  t_slp_rt  <- fit_mm_ladder(rt_ms ~ absent + (1 + absent | id_f) + (1 | order_f), vw$rt_anchor, FALSE)$chosen$elapsed
  t_slp_rat <- fit_mm_ladder(mood ~ absent + (1 + absent | id_f) + (1 | order_f), vw$probes, FALSE)$chosen$elapsed
  t_f1_bin  <- fit_mm_ladder(mw ~ absent + (1 | id_f) + (0 + absent_c | id_f) + (1 | order_f), vw$probes, TRUE)$chosen$elapsed
  t_f1_rt   <- fit_mm_ladder(rt_ms ~ absent + (1 | id_f) + (0 + absent_c | id_f) + (1 | order_f), vw$rt_anchor, FALSE)$chosen$elapsed
  t_f1_rat  <- fit_mm_ladder(mood ~ absent + (1 | id_f) + (0 + absent_c | id_f) + (1 | order_f), vw$probes, FALSE)$chosen$elapsed
  t_per_bin <- fit_mm_ladder(mw ~ absent + period_c + (1 | id_f) + (1 | order_f), vw$probes, TRUE)$chosen$elapsed
  t_per_rt  <- fit_mm_ladder(rt_ms ~ absent + period_c + (1 | id_f) + (1 | order_f), vw$rt_anchor, FALSE)$chosen$elapsed
  t_per_rat <- fit_mm_ladder(mood ~ absent + period_c + (1 | id_f) + (1 | order_f), vw$probes, FALSE)$chosen$elapsed
  # Also time full 3-optimizer ladder failure cost (bobyqa + nloptwrap + Nelder_Mead) on glmer & lmer RT
  t_3opt_bin <- sum(vapply(fit_mm_ladder(mw ~ absent + (1 + absent | id_f) + (1 | order_f), vw$probes, TRUE, force_all_opts = TRUE)$all, `[[`, numeric(1), "elapsed"))
  t_3opt_rt  <- sum(vapply(fit_mm_ladder(rt_ms ~ absent + (1 + absent | id_f) + (1 | order_f), vw$rt_anchor, FALSE, force_all_opts = TRUE)$all, `[[`, numeric(1), "elapsed"))
  c(anc_bin=t_anc_bin, anc_rt=t_anc_rt, anc_rat=t_anc_rat, anc_q=t_anc_q,
    slp_bin=t_slp_bin, slp_rt=t_slp_rt, slp_rat=t_slp_rat,
    f1_bin=t_f1_bin, f1_rt=t_f1_rt, f1_rat=t_f1_rat,
    per_bin=t_per_bin, per_rt=t_per_rt, per_rat=t_per_rat,
    opt3_bin=t_3opt_bin, opt3_rt=t_3opt_rt)
}
bm1 <- bench_mm(fv1, "e1")
bm2 <- bench_mm(fv2, "e2")
cat("  Full-size MM single-fit timings (sec):\n")
print(round(rbind(Exp1 = bm1, Exp2 = bm2), 3))

# Full-size bootstrap per-50-draw timings (serial on 1 core)
B_full_bench <- 50L
fsubs1 <- make_path_subsets(fv1)
fsubs2 <- make_path_subsets(fv2)
fp1 <- draw_participants(fv1$probes$id, B_full_bench, 20260601L)
fp2 <- draw_participants(fv2$probes$id, B_full_bench, 20260602L)
fb1 <- run_boot_suite(fsubs1, fp1, c(20260611L, 20260612L, 20260613L))
fb2 <- run_boot_suite(fsubs2, fp2, c(20260621L, 20260622L, 20260623L))

fpairs1 <- build_lag_pairs(fv1); fidx_p1 <- split_by_id(fpairs1)
fpairs2 <- build_lag_pairs(fv2); fidx_p2 <- split_by_id(fpairs2)
t0 <- proc.time()[["elapsed"]]
for (b in seq_len(B_full_bench)) {
  eval_t1_05_bc_once(fpairs1[unlist(fidx_p1[as.character(fp1[b, ])], use.names = FALSE), , drop = FALSE])
}
t_f05_e1 <- proc.time()[["elapsed"]] - t0
t0 <- proc.time()[["elapsed"]]
for (b in seq_len(B_full_bench)) {
  eval_t1_05_bc_once(fpairs2[unlist(fidx_p2[as.character(fp2[b, ])], use.names = FALSE), , drop = FALSE])
}
t_f05_e2 <- proc.time()[["elapsed"]] - t0

boot_full_50 <- c(
  anchor_e1 = fb1$t_anc, anchor_e2 = fb2$t_anc,
  t1_03_e1  = fb1$t_03,  t1_03_e2  = fb2$t_03,
  t1_04_e1  = fb1$t_04,  t1_04_e2  = fb2$t_04,
  t1_09_e1  = fb1$t_09,  t1_09_e2  = fb2$t_09,
  t1_05_e1  = t_f05_e1,  t1_05_e2  = t_f05_e2
)
cat("\n  Full-size bootstrap timings for B=50 draws (1 core, sec):\n")
print(round(boot_full_50, 3))

# Project to B=5000 (1 core) and B=20000 (if MC rule triggers on all checks)
scale_5000 <- 5000 / B_full_bench
proj_boot_1core_5000 <- boot_full_50 * scale_5000
cat("\n  Projected full-size B=5000 bootstrap (1 core, sec):\n")
print(round(proj_boot_1core_5000, 1))
cat(sprintf("  Total bootstrap B=5000 (1 core): %.1f s (%.1f min); on 4 cores (~3.2x): %.1f s (%.1f min)\n",
            sum(proj_boot_1core_5000), sum(proj_boot_1core_5000)/60,
            sum(proj_boot_1core_5000)/3.2, sum(proj_boot_1core_5000)/(3.2*60)))

# Save structured JSON summary
out <- list(
  host = list(r_version = R.version.string, cores = parallel::detectCores()),
  small_timings_sec = timings,
  full_mm_single_fit_sec = list(e1 = as.list(bm1), e2 = as.list(bm2)),
  full_boot_B50_1core_sec = as.list(boot_full_50),
  full_boot_B5000_1core_sec = as.list(proj_boot_1core_5000)
)
write_json(out, "review/step2_synthetic/audit_timings.json", auto_unbox = TRUE, pretty = TRUE)
cat("\nALL SYNTHETIC CHECKS COMPLETED.\n")
