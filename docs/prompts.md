# AI prompts

## System prompt
- **Purpose:** Establish a dietitian persona and safety constraints for every generation.
- **Technique:** Role prompting, negative constraints, JSON-only output, and user-language output.
- **Schema:** Global JSON rules, 30-second timeout, no diagnosis or prescription.

## Meal analysis
- **Purpose:** Convert free text into editable food items and advice.
- **Inputs:** Description, meal type, profile restrictions/goals, optional grounded nutrition.
- **Schema:** `items[]`, `healthScore`, `advice`, `flags`.
- **Technique:** Few-shot example, low temperature, grounding, length limits, and negative constraints.
- **Example:** One banana returns an item with calories and macro estimates plus a confidence score.

## Recipe generation
- **Purpose:** Create restriction-compliant recipe alternatives.
- **Inputs:** Ingredients, cuisine, meal type, time, servings, calorie cap, restrictions, allergies.
- **Schema:** Exactly three recipes with ingredient quantities, steps, times, serving nutrition, and tags.
- **Technique:** Forbidden-keyword injection, explicit JSON structure, 0.7 creative temperature, and guard revalidation.

## Snack alternatives
- **Purpose:** Discover healthier, restriction-safe substitutes for a favorite snack.
- **Inputs:** Snack name, real ground truth where available, profile restrictions/allergies.
- **Schema:** Five alternatives with better-for-you rationale, nutrition, prep location/tips, deltas, and closest taste flag.
- **Technique:** Food-discovery role, grounding, 5-output limit, local comparison recalculation, and negative constraints.

## Daily insight
- **Purpose:** Summarize the last seven days in a short, actionable way.
- **Inputs:** Recent meals and profile goals/restrictions.
- **Schema:** Plain text, maximum two sentences.
- **Technique:** Output limit, cautionary role framing, and cached one-call-per-day reuse.
