enum DietaryRestriction {
  vegetarian('Vegetarian', ['meat', 'poultry', 'fish']),
  vegan('Vegan', ['meat', 'poultry', 'fish', 'milk', 'egg', 'honey']),
  glutenFree('Gluten-free', ['wheat', 'barley', 'rye', 'gluten']),
  dairyFree('Dairy-free', ['milk', 'cheese', 'butter', 'cream', 'yogurt']),
  nutFree('Nut-free', ['peanut', 'almond', 'cashew', 'walnut', 'hazelnut']),
  halal('Halal', ['pork', 'gelatin', 'alcohol']),
  kosher('Kosher', ['pork', 'shellfish']),
  keto('Keto', ['sugar', 'grain', 'potato']),
  lowCarb('Low-carb', ['sugar', 'bread', 'rice', 'potato']),
  lowSodium('Low-sodium', ['salt', 'soy sauce', 'processed']),
  diabeticFriendly('Diabetic-friendly', ['added sugar', 'corn syrup']);

  const DietaryRestriction(this.displayLabel, this.forbiddenKeywords);

  final String displayLabel;
  final List<String> forbiddenKeywords;
}
