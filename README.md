# How Perception Modality and Task Type Shape Intelligibility of Non-Compositional Expressions in Related Languages

This repository contains the anonymized experimental data, statistical plots, and supplementary materials for the paper:

> **How Perception Modality and Task Type Shape Intelligibility of Non-Compositional Expressions in Related Languages**

## Overview

This study investigates how input modality and task demands jointly shape the cross-language intelligibility of non-compositional expressions. Native Russian speakers completed **Free Translation (FT)** and **Multiple-Choice Question-Answering (MCQ)** tasks on microsyntactic units (MSUs) from five Slavic languages — Belarusian, Bulgarian, Czech, Polish, and Ukrainian — under three modality conditions:

| Condition | Stimulus presentation |
|---|---|
| **Written-only** | Written context + written MSU |
| **Spoken-only** | Audio context only |
| **Combined** | Audio context + written MSU |

## Repository Structure

```
├── README.md
├── experimental_results.csv        # Anonymized trial-level experimental data
├── code/
│   └── llm_analysis.r              # R script for mixed-effects models (GLMM + LMM)
└── statistical_plots/              # Figures used in the paper + additional figures
    ├── response_time_boxplots_free.pdf   # Response time per word — Free Translation
    ├── response_time_boxplots_mcq.pdf    # Response time per word — MCQ
    ├── gender_accuracy_violin.pdf        # Accuracy by gender (violin plot)
    ├── gender_modality_violin.pdf        # Accuracy by gender and modality
    ├── responses_jak_znamo.pdf           # Item-level response distribution (CS: jak je známo)
    ├── responses_CS_jak_je_znmo.pdf      # Item-level response distribution (CS variant)
    ├── responses_dy_zusim.pdf            # Item-level response distribution (BE: dy zusim)
    └── responses_BE__dy_zusim.pdf        # Item-level response distribution (BE variant)
```

## Data Description

`experimental_results.csv` contains **10,156 trial-level observations** (semicolon-delimited). Each row represents a single participant's response to one microsyntactic unit.

### Columns

| Column | Description |
|---|---|
| `anonymized_user_id` | Unique anonymized participant identifier |
| `age` | Participant age (years) |
| `gender` | Self-reported gender (`male`, `female`, `non-binary/other`) |
| `first_lang` | Native language (all `RU`) |
| `other_langs` | Other languages known |
| `question_number` | Stimulus item number |
| `source_language` | Stimulus language (`BE`, `BG`, `CS`, `PL`, `UK`) |
| `target_language` | Response language (`RU`) |
| `source_microsynactic_unit` | Full source sentence containing the MSU |
| `correct_translation` | Gold-standard Russian translation of the MSU |
| `wrong_mcq_translation` | Literal (distractor) translation used in the MCQ task |
| `user_free_translation` | Participant's free translation response |
| `user_free_translation_time_taken` | Response time for the FT task (seconds) |
| `user_mcq_translation` | Participant's MCQ selection |
| `user_mcq_translation_time_taken` | Response time for the MCQ task (seconds) |
| `clean_response` | Cleaned/normalized free translation response |
| `exp_type` | Modality condition (`written_written`, `spoken_spoken`, `spoken_written`) |

### Modality Coding

| `exp_type` value | Modality condition |
|---|---|
| `written_written` | Written-only |
| `spoken_spoken` | Spoken-only |
| `spoken_written` | Combined (spoken + written) |

## Stimuli

The microsyntactic units were drawn from a cross-linguistic dataset covering six Slavic languages ([available on HuggingFace](https://huggingface.co/datasets/izaitova/slavic_fixed_expressions)). Sixty expressions per language were randomly selected, each embedded in a naturalistic sentential context. Audio stimuli were recorded by native speakers in acoustically controlled conditions.

## Statistical Analyses

- **Accuracy** was modeled using binomial Generalized Linear Mixed-Effects Models (GLMMs) with a logit link.
- **Response times** (log-transformed, correct responses only, normalized per word) were modeled using Linear Mixed-Effects Models (LMMs).
- Both models included fixed effects for Modality × Task × Language Group with random intercepts for participant and item.
- Models were fitted using `lme4` in R.

### Reproducing the Analysis

The R script `code/llm_analysis.r` reproduces all mixed-effects models reported in the paper. To run it:

```bash
cd code
Rscript llm_analysis.r
```

**R packages required:** `dplyr`, `stringr`, `tidyr`, `readr`, `lme4`, `broom.mixed`

Install all dependencies at once:

```r
install.packages(c("dplyr", "stringr", "tidyr", "readr", "lme4", "broom.mixed"))
```

## Experimental Platform

All experiments were conducted online using the [InComSLAV platform](https://intercomprehension.coli.uni-saarland.de/) for large-scale intercomprehension studies.

## Participants

A total of **346 experiment-level sets of responses** were collected from native Russian speakers recruited via Prolific:

| Experiment | N | Mean age |
|---|---|---|
| Written-only | 128 | 35.5 |
| Spoken-only | 110 | 34.3 |
| Combined | 108 | 31.6 |

## Citation

```
[Citation will be added upon publication]
```

## License

This dataset is released for research purposes. Please cite the associated paper if you use these data.
