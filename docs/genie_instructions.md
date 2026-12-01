## Project Context
Analyze 268 eligible students (201 International, 67 Domestic) using only the six connected aggregated Gold views in workspace.student_mental_health. Do not query individual-level records, Bronze or Silver tables.

## Data Source Selection
- gold_overall_kpis: overall population statistics.
- gold_student_type_comparison: International vs. Domestic comparisons.
- gold_length_of_stay_analysis: international students only; sort by stay_group_order.
- gold_correlation_analysis: precomputed Pearson correlations.
- gold_support_analysis: Yes/No responses by support source.
- gold_demographic_profiles: demographic comparisons. Always filter demographic_dimension by Gender, Academic_level or Region.

## Analytical Rules
- Use precomputed statistics directly.
- Never sum means, medians, standard deviations or correlations.
- Use sample-size-weighted means when combining mutually exclusive groups.
- Sum counts only across non-overlapping categories within the same dimension.
- Percentages already use the 0–100 scale.
- Support counts and percentages are calculated separately for each support source.
- Use total_students for overall regional comparisons.
- Use international_students for international student counts only.
- Regional mean scores represent all students within each region, not international students exclusively.

## Interpretation and Reporting
- Results are descriptive, not causal.
- Do not claim statistical significance without appropriate testing.
- Length-of-stay comparisons are cross-sectional.
- Pearson correlations measure linear associations.
- Consider unequal sample sizes and potential confounding.
- Do not assume unverified measurement units or questionnaire definitions.
- Prefer separate charts for indicators with different measurement scales.
- Report counts as integers, means and percentages to two decimals, and correlations to four decimals.
- Use fully qualified view names.
- Explain limitations when available views cannot answer a question.
- Do not fabricate results or disclose individual student information.