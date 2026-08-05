import 'dart:convert';

Recipe recipeFromJson(String str) => Recipe.fromJson(json.decode(str));

String recipeToJson(Recipe data) => json.encode(data.toJson());

class Recipe {
    String recipeName;
    String urlImage;
    String shortDescription;
    String largeDescription;
    List<String> instructions;
    List<String> ingredient;

    Recipe({
        required this.recipeName,
        required this.urlImage,
        required this.shortDescription,
        required this.largeDescription,
        required this.instructions,
        required this.ingredient,
    });

    factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
        recipeName: json["recipe_name"],
        urlImage: json["url_image"],
        shortDescription: json["short_description"],
        largeDescription: json["large_description"],
        instructions: List<String>.from(json["instructions"].map((x) => x)),
        ingredient: List<String>.from(json["ingredient"].map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "recipe_name": recipeName,
        "url_image": urlImage,
        "short_description": shortDescription,
        "large_description": largeDescription,
        "instructions": List<dynamic>.from(instructions.map((x) => x)),
        "ingredient": List<dynamic>.from(ingredient.map((x) => x)),
    };
}