# Ideate: User journeys

## Sara — Quick logging

| Stage | Actions | Emotion | Opportunity |
|---|---|---|---|
| Enter app | Open dashboard and tap Log meal | Neutral | Persistent central action |
| Describe meal | Type lunch description | Time-pressured | Multiline input and meal-type default |
| Review | Check items and totals | Reassured | Quantity editing and source badges |
| Save | Save and receive Undo | Relieved | Offline-first confirmation |

## Ahmed — Snack discovery

| Stage | Actions | Emotion | Opportunity |
|---|---|---|---|
| Notice craving | Search favorite snack | Curious | Popular snack shortcuts |
| Compare | Review original and alternatives | Cautious | Local calorie/sugar/sodium deltas |
| Choose | Open prep tip or favorite swap | Hopeful | Fits-diet badge and simple directions |
| Track | Log as snack | Confident | Prefilled meal logging |

## Mona — Recipe generation

| Stage | Actions | Emotion | Opportunity |
|---|---|---|---|
| Set context | Add ingredients and vegan rule | Focused | Profile restrictions applied automatically |
| Generate | Review three recipes | Interested | Macro and time summaries |
| Prepare | Scale servings and check steps | Energized | Live nutrition and ingredient scaling |
| Reuse | Save or cook and log | Satisfied | Synced favorites and meal creation |

## Information architecture

```mermaid
flowchart LR
  Welcome --> Auth
  Auth --> Onboarding
  Onboarding --> Shell
  Shell --> Dashboard
  Shell --> History
  Shell --> LogMeal
  Shell --> Recipes
  Shell --> Discover
  Shell --> Settings
  History --> MealDetail
  MealDetail --> LogMeal
  MealDetail --> Recipes
  MealDetail --> Discover
  Recipes --> RecipeDetail
  Discover --> LogMeal
```
