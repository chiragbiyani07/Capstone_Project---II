# AI-Assisted Workflow Log

## Task
Draft Context, Insight and Recommendation text for the Zepto festive stocking-risk memo from already-verified output tables.

## Context
The exercise uses simulated 88-week sales history, clean-week baselines, category festive uplifts, committed quantities and a spreadsheet risk model for the eight Focus List SKUs.

## Constraints
Writing only; do not calculate or invent numbers, causes, promotions or operational explanations. Name both sides of every comparison. Avoid hype words. Keep Headline, Context, Insight and Recommendation together within 250 words. Recommendations begin with a verb and include an owner role and due date.

## Format
Return concise Markdown with Headline, Context, Insight, Recommendation and a separate Limitations section.

## First-draft problems and prompt fixes
1. The first draft attributed higher demand to promotions, which the dataset does not record. Prompt fix: explicitly prohibit causal attribution and require “cause unknown” when the evidence does not identify a cause.
2. The first draft said commitments were “below plan” without naming the benchmark. Prompt fix: require comparisons to say “committed weekly units versus planned weekly units”.
3. The first draft described distribution shape using the mean alone. Prompt fix: require the mean-minus-median test and the exact 0.5 × standard deviation threshold.

## Validation Note
- **Title:** Zepto Festive Demand Plan — SQL, Python & Spreadsheet Stocking-Risk Review.
- **Sources:** Assignment brief, generated SQLite database, SQL exports, Python output and workbook calculations.
- **AI usage:** Memo drafting and wording refinement only; no AI recomputation of analysis values.
- **Manual checks actually performed:** Database table counts, SQL checkpoint queries, CSV row counts, Python script execution, and workbook formulas/conditional-formatting setup.
- **Changes made:** Removed unsupported cause claims, named comparison benchmarks, and stated the shape-flag outcome with its threshold.
- **Analysis limits:** Simulated dataset, weekly aggregation, stock-out proxy, normal-distribution assumption and absent promotion/supplier-capacity variables.
