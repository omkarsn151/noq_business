class AddressSuggestionModel {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  const AddressSuggestionModel({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  factory AddressSuggestionModel.fromJson(Map<String, dynamic> json) {
    final description = json['description'] as String? ?? '';
    return AddressSuggestionModel(
      placeId: json['place_id'] as String,
      description: description,
      mainText: json['main_text'] as String? ?? description,
      secondaryText: json['secondary_text'] as String? ?? '',
    );
  }
}
