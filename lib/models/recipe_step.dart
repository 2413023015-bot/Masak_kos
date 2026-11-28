/// Satu langkah memasak yang berurutan dari tabel `recipe_steps`.
class RecipeStep {
  const RecipeStep({
    required this.id,
    required this.recipeId,
    required this.stepNumber,
    required this.instruction,
  });

  final String id;
  final String recipeId;
  final int stepNumber;
  final String instruction;

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      id: json['id'] as String,
      recipeId: json['recipe_id'] as String,
      stepNumber: (json['step_number'] as num).toInt(),
      instruction: json['instruction'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipe_id': recipeId,
      'step_number': stepNumber,
      'instruction': instruction,
    };
  }
}
