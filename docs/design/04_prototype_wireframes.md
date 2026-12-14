# Prototype wireframes

## Phone shell
```text
+------------------------------+
| AppBar            sync [i]  |
|------------------------------|
| content (1 column)           |
|                              |
|         [ + Log meal ]       |
|------------------------------|
| Dashboard History  Recipes  |
| Discover                     |
+------------------------------+
```

## Tablet and desktop shell
```text
+----+-------------------------+
| Rail| AppBar                 |
| DB | content centered <=1100|
| HT |                         |
| R  |                         |
| D  | [+ Extended Log]        |
+----+-------------------------+
```

## Welcome / onboarding
```text
[illustration]  "Eat with confidence"
3 progress dots
[Back]             [Get started ->]
```

## Auth
```text
Logo
Email [................]
Password [........] [eye]
[Continue]  [Continue as guest]
Create account link
```

## Dashboard
```text
Hero card: greeting / calories ring / streak
+------------+ +------------+
| Macro donut| | week bars  |
+------------+ +------------+
Nutrient trend
Today's meals
AI insight + disclaimer
```

## Log meal
```text
Description [multi-line]
Meal type segmented
Date/time
[Analyze]
Review totals / editable items / advice
[Save]
```

## History grid
Phone uses 2 columns, 600–900 uses 3, 900–1200 uses 4, and >=1200 uses 5.
Each card is a Stack: meal gradient, watermark icon, type chip, score, scrim, calories.

## Meal detail and recipe/detail
Each uses a Stack hero, nutrition table or ingredients, steps/checklists, disclaimer, and primary action.

## Discover
Search header → original snack card → 1/2/3-column alternatives grid depending on width.
