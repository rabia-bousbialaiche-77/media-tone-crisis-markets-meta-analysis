# 03_meta_analysis_pipeline.R
# Three-level correlated-and-hierarchical-effects (CHE) meta-analysis with CR2 inference.
# Run from the project root: Rscript scripts/03_meta_analysis_pipeline.R
#
# Changes against scripts/legacy/03_meta_analysis_pipeline.R
#  1. effect_sign_standardized is applied once. The legacy code applied it twice to F
#     statistics (which cancelled the sign) and mixed outcome direction with tone direction.
#     It now orients TONE only: after orientation, larger = more positive tone.
#  2. Returns and volatility are never pooled together.
#  3. Sampling variance of Fisher's z uses the residual df: v = 1/(df - 1).
#  4. Estimates that share a sample get correlated sampling errors (vcalc, rho = 0.6).
#     Disjoint sub-samples (sample_id: regimes, periods, markets) are independent.
#  5. p_value is accepted as a statistic type (two-sided p, sign taken from beta_coef).
#  6. FAT-PET-PEESE is run on Fisher's z, whose SE does not depend on the effect itself.

suppressPackageStartupMessages({library(metafor); library(clubSandwich)})
d <- read.csv("data/processed/meta_analysis_coding_template.csv", encoding = "UTF-8", check.names = FALSE)
names(d)[1] <- "study_id"
stopifnot(nrow(d) > 0)
num <- function(x) suppressWarnings(as.numeric(x))
for (v in c("sample_n","df","stat_value","beta_coef","beta_se","effect_sign_standardized")) d[[v]] <- num(d[[v]])

t_raw <- with(d, ifelse(stat_type %in% c("t_stat","z_stat"), stat_value,
              ifelse(stat_type == "beta_se", beta_coef / beta_se,
              ifelse(stat_type == "p_value", sign(beta_coef) * suppressWarnings(qt(stat_value / 2, df, lower.tail = FALSE)), NA))))
r_raw <- ifelse(d$stat_type == "r_corr", d$stat_value, t_raw / sqrt(t_raw^2 + d$df))
d$t_equiv <- t_raw * d$effect_sign_standardized
d$pcc <- r_raw * d$effect_sign_standardized
d$yi  <- atanh(d$pcc); d$vi <- 1 / (d$df - 1); d$sei <- sqrt(d$vi)
stopifnot(all(is.finite(d$yi)), all(is.finite(d$vi)))
d$lab <- paste0(d$authors, " (", d$year, ")")
write.csv(d, "output/tables/meta_effects_computed.csv", row.names = FALSE)

RHO <- 0.6
fitmv <- function(x, mods = NULL, rho = RHO) {
  V <- vcalc(vi, cluster = study_id, subgroup = sample_id, obs = effect_id, data = x, rho = rho)
  if (is.null(mods)) rma.mv(yi, V, random = ~ 1 | study_id/effect_id, data = x, method = "REML", sparse = TRUE)
  else rma.mv(yi, V, mods = mods, random = ~ 1 | study_id/effect_id, data = x, method = "REML", sparse = TRUE)
}
summ <- function(x, label, rho = RHO) {
  k <- nrow(x); m <- length(unique(x$study_id)); f <- fitmv(x, rho = rho)
  ct <- conf_int(f, vcov = "CR2", cluster = x$study_id); tt <- coef_test(f, vcov = "CR2", cluster = x$study_id)
  W <- diag(1/x$vi); X <- matrix(1, k); P <- W - W %*% X %*% solve(t(X) %*% W %*% X) %*% t(X) %*% W
  typ <- (k - 1) / sum(diag(P)); s <- f$sigma2
  psd <- sqrt(ct$SE^2 + sum(s)); tc <- qt(.975, max(m - 2, 1))
  data.frame(model = label, rho = rho, k_estimates = k, n_studies = m, pooled_z = ct$beta, se_CR2 = ct$SE,
    df_satt = ct$df, p_value = tt$p_Satt, pooled_r = tanh(ct$beta), ci_lb = tanh(ct$CI_L), ci_ub = tanh(ct$CI_U),
    pi_lb = tanh(ct$beta - tc*psd), pi_ub = tanh(ct$beta + tc*psd),
    tau2_between = s[1], tau2_within = s[2], I2_total = 100*sum(s)/(sum(s)+typ),
    I2_between = 100*s[1]/(sum(s)+typ), Q = f$QE, Q_p = f$QEp)
}
RA <- subset(d, outcome_category == "Returns")
RI <- subset(RA, sensitivity_flag != "N_not_reported")    # with the interaction-only estimate of Karoubi and Seeballack
RK <- subset(RI, sensitivity_flag != "interaction_only")
RX <- subset(RI, sensitivity_flag != "conditional_lag")
R  <- subset(RK, sensitivity_flag != "conditional_lag")   # lagged tone from models that also hold same-day tone
VA <- subset(d, outcome_category == "Volatility")
V  <- subset(VA, sensitivity_flag == "")

main <- rbind(summ(R, "Returns, baseline"), summ(V, "Volatility, baseline"))
write.csv(main, "output/tables/meta_overall_summary.csv", row.names = FALSE); print(main, digits = 3)

# Robustness
# dfalt recomputes z and its variance after changing the residual df of estimates whose df is approximated
dfalt <- function(x, g) { a <- x$df_basis == "approx" & x$stat_type != "r_corr"
  nd <- ifelse(a, g(x$sample_n, x$df), x$df); x$yi[a] <- atanh(x$t_equiv[a] / sqrt(x$t_equiv[a]^2 + nd[a])); x$vi <- 1 / (nd - 1); x$sei <- sqrt(x$vi); x }
rob <- list(summ(R, "Returns, rho = 0.3", .3), summ(R, "Returns, rho = 0.8", .8),
  summ(subset(R, sensitivity_flag == ""), "Returns, without market-supervised tone"),
  summ(subset(R, stat_type != "r_corr"), "Returns, regression estimates only"),
  summ(subset(R, df_basis == "exact"), "Returns, exact df only"),
  summ(subset(R, horizon == "Predictive"), "Returns, predictive (tone precedes return)"),
  summ(subset(RK, horizon == "Predictive"), "Returns, predictive, adding conditional lags (Lee, Smales)"),
  summ(subset(RA, horizon == "Predictive" & sensitivity_flag != "conditional_lag"), "Returns, predictive, adding Chen et al. (N from calendar)"),
  summ(subset(R, study_id != "R206"), "Returns, without Taffler et al. (quarterly, at most 14 observations)"),
  summ(subset(R, study_id != "R206" & horizon == "Contemporaneous"), "Returns, contemporaneous, without Taffler et al."),
  summ(subset(R, horizon == "Contemporaneous"), "Returns, contemporaneous"),
  summ(subset(R, asset_class == "Equities"), "Returns, equities only"),
  summ(RX, "Returns, adding Karoubi and Seeballack (interaction only)"),
  summ(transform(RX, yi = ifelse(study_id == "R143", -yi, yi)), "Returns, adding Karoubi and Seeballack with sign reversed"),
  summ(subset(R, study_id != "R206" & sensitivity_flag == ""), "Returns, without Taffler et al. and market-supervised tone"),
  summ(dfalt(R, function(n, df) n - 2), "Returns, approximated df set to N - 2"),
  summ(dfalt(R, function(n, df) pmax(n - 2 * (n - df), 5)), "Returns, approximated df with twice the deduction"),
  summ(V, "Volatility, rho = 0.3", .3), summ(V, "Volatility, rho = 0.8", .8),
  summ(subset(VA, sensitivity_flag != "common_regressor"), "Volatility, adding Hsu et al. and Guo (N from calendar)"),
  summ(VA, "Volatility, adding Hsu et al., Guo and Bai et al."),
  summ(subset(V, stat_type != "r_corr"), "Volatility, regression estimates only"))
rob <- do.call(rbind, rob); write.csv(rob, "output/tables/meta_robustness.csv", row.names = FALSE); print(rob[,c(1:4,7:11)], digits = 3, row.names = FALSE)

loo <- do.call(rbind, lapply(list(Returns = R, Volatility = V), function(x) do.call(rbind, lapply(unique(x$study_id), function(s) {
  o <- summ(subset(x, study_id != s), paste("without", x$lab[x$study_id == s][1])); cbind(outcome = x$outcome_category[1], o) }))))
write.csv(loo, "output/tables/meta_leave_one_out.csv", row.names = FALSE); print(loo[,c("outcome","model","pooled_r","ci_lb","ci_ub","df_satt","p_value")], digits = 3, row.names = FALSE)

# Funnel asymmetry on Fisher's z
bias <- do.call(rbind, lapply(list(Returns = R, `Returns (no supervised tone)` = subset(R, sensitivity_flag == ""), `Returns (without Taffler et al.)` = subset(R, study_id != "R206"), Volatility = V), function(x) {
  p <- fitmv(x, ~ sei); q <- fitmv(x, ~ vi)
  a <- coef_test(p, vcov = "CR2", cluster = x$study_id); b <- coef_test(q, vcov = "CR2", cluster = x$study_id)
  u <- lm(yi ~ 1, weights = 1/vi, data = x); uc <- coef_test(u, vcov = "CR2", cluster = x$study_id)
  data.frame(k = nrow(x), m = length(unique(x$study_id)), PET_z = a$beta[1], PET_p = a$p_Satt[1], PET_df = a$df_Satt[1],
    FAT_slope = a$beta[2], FAT_p = a$p_Satt[2], FAT_df = a$df_Satt[2], PEESE_z = b$beta[1], PEESE_p = b$p_Satt[1], PEESE_df = b$df_Satt[1], UWLS_z = uc$beta, UWLS_p = uc$p_Satt, UWLS_df = uc$df_Satt) }))
bias <- cbind(sample = rownames(bias), bias)
write.csv(bias, "output/tables/meta_publication_bias_fat_pet_peese.csv", row.names = FALSE); print(bias, digits = 3, row.names = FALSE)

# Moderators, one at a time (few clusters: Satterthwaite df below 4 is not interpretable)
mod1 <- function(x, var, ref) {
  x <- x[x[[var]] %in% names(which(table(x[[var]]) > 0)), ]; x[[var]] <- relevel(factor(x[[var]]), ref = ref)
  f <- fitmv(x, as.formula(paste("~", var))); a <- coef_test(f, vcov = "CR2", cluster = x$study_id)
  ns <- sapply(levels(x[[var]]), function(l) length(unique(x$study_id[x[[var]] == l])))
  data.frame(outcome = x$outcome_category[1], moderator = var, reference = ref, term = sub(paste0("^", var), "", rownames(a)),
    b = a$beta, se = a$SE, df = a$df_Satt, p = a$p_Satt, studies = as.integer(ns)) }
mg <- function(m) ifelse(m == "Lexicon_Dictionary", "Lexicon", ifelse(m %in% c("Not_Reported", "Commercial_Index_RavenPack"), NA, "ML_or_Transformer"))   # vendor indices left out
R$method_g <- mg(R$sentiment_method); V$method_g <- mg(V$sentiment_method)
R$neg <- ifelse(R$tone_polarity == "negative", "Negative", "NetOrPositive")
mr <- rbind(mod1(R, "horizon", "Contemporaneous"), mod1(subset(R, !is.na(method_g)), "method_g", "Lexicon"), mod1(R, "neg", "NetOrPositive"),
  mod1(subset(R, regime_state != "Mixed"), "regime_state", "Tranquil"), mod1(subset(R, market_type != "Global_Mixed"), "market_type", "Developed"),
  mod1(subset(V, regime_state != "Mixed"), "regime_state", "Tranquil"), mod1(subset(V, !is.na(method_g)), "method_g", "Lexicon"), mod1(subset(V, market_type != "Global_Mixed"), "market_type", "Developed"))
write.csv(mr, "output/tables/meta_regression.csv", row.names = FALSE); print(mr, digits = 3)

# Within-study crisis minus tranquil contrast (same authors, same measure, same model)
S <- subset(rbind(R[, names(d)], V[, names(d)]), regime_state != "Mixed")
con <- do.call(rbind, lapply(split(S, paste(S$outcome_category, S$study_id)), function(x) {
  if (length(unique(x$regime_state)) < 2) return(NULL)
  g <- function(s) { y <- subset(x, regime_state == s); c(mean(y$yi), (if (nrow(y) == 1) y$vi else sum(vcalc(vi, cluster = study_id, subgroup = sample_id, obs = effect_id, data = y, rho = RHO)))/nrow(y)^2, nrow(y)) }
  a <- g("Crisis"); b <- g("Tranquil"); e <- a[1]-b[1]; s <- sqrt(a[2]+b[2])
  data.frame(outcome = x$outcome_category[1], study = x$lab[1], k_crisis = a[3], k_tranquil = b[3], z_crisis = a[1], se_crisis = sqrt(a[2]), z_tranquil = b[1], se_tranquil = sqrt(b[2]), diff = e, se = s, z = e/s, p = 2*pnorm(-abs(e/s))) }))
write.csv(con, "output/tables/meta_within_study_regime_contrast.csv", row.names = FALSE); print(con, digits = 3, row.names = FALSE)

# Study-level aggregates for the forest plots
aggf <- function(x) { x <- x[, names(d)]
  e <- escalc(measure = "GEN", yi = yi, vi = vi, data = x); V0 <- vcalc(vi, cluster = study_id, subgroup = sample_id, obs = effect_id, data = x, rho = RHO)
  a <- aggregate(e, cluster = study_id, V = V0)
  data.frame(outcome = a$outcome_category, study = a$lab, k = as.integer(table(x$study_id)[a$study_id]), z = as.numeric(a$yi), se = sqrt(a$vi), n = a$sample_n) }
agg <- rbind(aggf(R), aggf(V))
write.csv(agg, "output/tables/meta_study_aggregates.csv", row.names = FALSE); print(agg, digits = 3)

# Step-function selection model on one aggregate per study (steps at one-sided p = 0.025)
sel <- do.call(rbind, lapply(list(
    list("Returns", aggf(R), "greater"),
    list("Returns (no supervised tone)", aggf(subset(R, sensitivity_flag == "")), "greater"),
    list("Returns (without Taffler et al.)", aggf(subset(R, study_id != "R206")), "greater"),
    list("Volatility", aggf(V), "less")), function(L) {
  u <- rma(z, sei = se, data = L[[2]], method = "ML"); m <- selmodel(u, type = "stepfun", steps = .025, alternative = L[[3]])
  data.frame(sample = L[[1]], studies = u$k, z_unadjusted = u$beta[1], lb_unadj = u$ci.lb, ub_unadj = u$ci.ub, tau2_unadj = u$tau2,
    z_adjusted = m$beta[1], lb_adj = m$ci.lb, ub_adj = m$ci.ub, p_adj = m$pval, tau2_adj = m$tau2, delta = m$delta[2], delta_lb = m$ci.lb.delta[2], delta_ub = m$ci.ub.delta[2],
    LRT = m$LRT, LRT_p = m$LRTp, k_significant = sum(pnorm(L[[2]]$z / L[[2]]$se, lower.tail = L[[3]] == "less") < .025)) }))
write.csv(sel, "output/tables/meta_selection_model.csv", row.names = FALSE); print(sel, digits = 3, row.names = FALSE)

# Within-study contrasts with both estimates from the same study
# avg: mean of a set of estimates and its variance (0.6 within sample). The two sides are treated as independent, which overstates the error of a difference
avg <- function(y) c(mean(y$yi), (if (nrow(y) == 1) y$vi else sum(vcalc(vi, cluster = study_id, subgroup = sample_id, obs = effect_id, data = y, rho = RHO))) / nrow(y)^2, nrow(y))
pair <- function(x, type, A, B) { a <- avg(A); b <- avg(B); e <- a[1] - b[1]; s <- sqrt(a[2] + b[2])
  data.frame(contrast = type, study = x$lab[1], k_first = a[3], k_second = b[3], z_first = a[1], z_second = b[1], diff = e, se = s, p = 2 * pnorm(-abs(e / s))) }
tim <- do.call(rbind, lapply(c("R005", "R032", "R233"), function(s) { x <- subset(RK, study_id == s)
  if (s == "R005") x <- subset(x, sub(".*\\((.*)\\).*", "\\1", sub("\\. .*", "", notes)) %in% sub(".*\\((.*)\\).*", "\\1", sub("\\. .*", "", x$notes[x$horizon == "Predictive"])))
  if (s == "R233") x <- subset(x, grepl("Table 2 col (2|4)", notes))
  pair(x, "Same period minus next period", subset(x, horizon == "Contemporaneous"), subset(x, horizon == "Predictive")) }))
pol <- do.call(rbind, lapply(c("R001", "R206", "R233"), function(s) { x <- subset(R, study_id == s & tone_polarity != "net")
  pair(x, "Negative minus positive tone", subset(x, tone_polarity == "negative"), subset(x, tone_polarity == "positive")) }))
wit <- rbind(tim, pol); write.csv(wit, "output/tables/meta_within_study_timing_polarity.csv", row.names = FALSE); print(wit, digits = 3, row.names = FALSE)
rc <- subset(con, outcome == "Returns"); w <- 1 / rc$se^2; cat("Fixed-effect mean of the regime contrasts:", sum(w * rc$diff) / sum(w), "se", 1 / sqrt(sum(w)), "weights", round(100 * w / sum(w), 1), "\n")
w <- w[-3]; rr <- rc[-3, ]; cat("Without IPO returns:", sum(w * rr$diff) / sum(w), "se", 1 / sqrt(sum(w)), "\n")
u <- rma(diff, sei = se, data = rc, method = "REML", test = "knha"); write.csv(data.frame(model = c("fixed", "fixed_without_IPO", "random"), mean = c(sum(1/rc$se^2*rc$diff)/sum(1/rc$se^2), sum(w*rr$diff)/sum(w), u$beta[1]), se = c(1/sqrt(sum(1/rc$se^2)), 1/sqrt(sum(w)), u$se), p = c(NA, NA, u$pval)), "output/tables/meta_regime_contrast_means.csv", row.names = FALSE)
cat("Random effects:", u$beta[1], "se", u$se, "tau2", u$tau2, "p", u$pval, "\n")
cat("R", as.character(getRversion()), "metafor", as.character(packageVersion("metafor")), "clubSandwich", as.character(packageVersion("clubSandwich")), "\n")
