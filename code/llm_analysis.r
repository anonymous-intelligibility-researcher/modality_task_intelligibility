# =============================================================================
# Mixed-Effects Models: Accuracy and Response Time
#
# This script fits the mixed-effects models reported in the paper:
#   - Binomial GLMM for accuracy (correct vs. incorrect)
#   - Linear mixed model for log-transformed response time
#
# Both models use:
#   Modality x Task x Language Group + (1|Item) + (1|Participant)
#
# Baselines:
#   Modality      = Combined (spoken-written)
#   Task          = Free Translation
#   Language Group = East Slavic (BE, UK)
#
# Requirements: R >= 4.0
# Packages:     dplyr, stringr, tidyr, readr, lme4, broom.mixed
# =============================================================================

library(dplyr)
library(stringr)
library(broom.mixed)
library(lme4)
library(tidyr)

# ── 1. Load data ─────────────────────────────────────────────────────────────
# Expects experimental_results.csv one level up (i.e. run from code/ directory)
df <- readr::read_delim(
  file.path("..", "experimental_results.csv"),
  show_col_types = FALSE,
  delim = ";"
)

cat("Loaded", nrow(df), "rows\n")

# ── 2. Compute accuracy for both tasks ──────────────────────────────────────
normalize_txt <- function(x) {
  x %>%
    tolower() %>%
    str_squish() %>%
    str_replace_all("[[:punct:]]+", " ")
}

df <- df %>%
  mutate(
    correct_norm = normalize_txt(correct_translation),
    free_norm    = normalize_txt(clean_response),
    mcq_norm     = normalize_txt(user_mcq_translation),
    is_correct_free = as.integer(!is.na(free_norm) & free_norm == correct_norm),
    is_correct_mcq  = as.integer(!is.na(mcq_norm)  & mcq_norm  == correct_norm)
  )

# ── 3. Language group (baseline = East: BE, UK) ─────────────────────────────
df <- df %>%
  mutate(
    lang_group = case_when(
      source_language %in% c("BE", "UK") ~ "East",
      source_language %in% c("PL", "CS") ~ "West",
      source_language %in% c("BG")       ~ "South",
      TRUE ~ NA_character_
    ),
    lang_group = factor(lang_group)
  ) %>%
  filter(!is.na(lang_group))

df$lang_group <- relevel(df$lang_group, ref = "East")

# ── 4. Modality baseline = spoken_written (Combined) ────────────────────────
df <- df %>%
  mutate(
    exp_type = factor(exp_type),
    exp_type = relevel(exp_type, ref = "spoken_written")
  )

# ── 5. Pivot to long format for accuracy ────────────────────────────────────
df_long <- df %>%
  select(anonymized_user_id, source_microsynactic_unit, exp_type, lang_group,
         is_correct_free, is_correct_mcq) %>%
  pivot_longer(
    cols = c(is_correct_free, is_correct_mcq),
    names_to = "task",
    names_prefix = "is_correct_",
    values_to = "is_correct"
  ) %>%
  mutate(
    task = factor(task, levels = c("free", "mcq")),
    task = relevel(task, ref = "free")
  )

# =============================================================================
# 6. Accuracy model: Binomial GLMM
# =============================================================================
cat("\n=== Fitting Accuracy Model (GLMM) ===\n")

m_acc <- glmer(
  is_correct ~ exp_type * task * lang_group +
    (1 | source_microsynactic_unit) + (1 | anonymized_user_id),
  data   = df_long,
  family = binomial()
)

cat("AIC:", AIC(m_acc), "\n")
cat("BIC:", BIC(m_acc), "\n\n")

cat("Fixed effects:\n")
print(summary(m_acc)$coefficients)

cat("\nAnova (Type I):\n")
print(anova(m_acc))

# =============================================================================
# 7. Response Time model: LMM on log(RT + 1)
# =============================================================================

# Pivot RT to long format
df_rt <- df %>%
  select(anonymized_user_id, source_microsynactic_unit, exp_type, lang_group,
         user_free_translation_time_taken, user_mcq_translation_time_taken) %>%
  pivot_longer(
    cols = c(user_free_translation_time_taken, user_mcq_translation_time_taken),
    names_to = "task",
    values_to = "rt"
  ) %>%
  mutate(
    task = ifelse(task == "user_free_translation_time_taken", "free", "mcq"),
    task = factor(task, levels = c("free", "mcq")),
    task = relevel(task, ref = "free")
  ) %>%
  filter(rt >= 0) %>%
  mutate(log_rt = log(rt + 1))

cat("\n=== Fitting Response Time Model (LMM) ===\n")

m_rt <- lmer(
  log_rt ~ exp_type * task * lang_group +
    (1 | source_microsynactic_unit) + (1 | anonymized_user_id),
  data = df_rt
)

cat("AIC:", AIC(m_rt), "\n")
cat("BIC:", BIC(m_rt), "\n\n")

cat("Fixed effects:\n")
print(summary(m_rt)$coefficients)

cat("\nAnova (Type I):\n")
print(anova(m_rt))

# =============================================================================
# 8. Tidy summaries of fixed effects
# =============================================================================

cat("\n\n=== Accuracy Model: Fixed Effects (excl. intercept) ===\n")
tidy_acc <- broom.mixed::tidy(m_acc, effects = "fixed") %>%
  filter(term != "(Intercept)") %>%
  mutate(sig = case_when(
    p.value < .001 ~ "***",
    p.value < .01  ~ "**",
    p.value < .05  ~ "*",
    TRUE           ~ ""
  )) %>%
  select(term, estimate, std.error, p.value, sig)
print(as.data.frame(tidy_acc), digits = 3)

cat("\n=== Response Time Model: Fixed Effects (excl. intercept) ===\n")
tidy_rt <- broom.mixed::tidy(m_rt, effects = "fixed") %>%
  filter(term != "(Intercept)") %>%
  mutate(
    p.value = 2 * pnorm(-abs(statistic)),
    sig = case_when(
      p.value < .001 ~ "***",
      p.value < .01  ~ "**",
      p.value < .05  ~ "*",
      TRUE           ~ ""
    )
  ) %>%
  select(term, estimate, std.error, p.value, sig)
print(as.data.frame(tidy_rt), digits = 3)

cat("\nDone.\n")
