import 'package:json_annotation/json_annotation.dart';

part 'review.g.dart';

/// Model ulasan tanaman dari endpoint `/reviews/api/plants/<id>/`.
@JsonSerializable(fieldRename: FieldRename.snake)
class Review {
  const Review({
    this.id,
    this.plant,
    this.user,
    this.username = '',
    required this.rating,
    this.comment = '',
    this.createdAt,
    this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;

  @JsonKey(includeToJson: false)
  final String? plant;

  @JsonKey(includeToJson: false)
  final int? user;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String username;

  final int rating;

  @JsonKey(defaultValue: '')
  final String comment;

  @JsonKey(includeToJson: false)
  final DateTime? createdAt;

  @JsonKey(includeToJson: false)
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$ReviewToJson(this);
}
