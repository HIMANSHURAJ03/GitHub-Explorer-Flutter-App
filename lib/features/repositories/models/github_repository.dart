import 'package:intl/intl.dart';

class GithubRepository {
  const GithubRepository({
    required this.name,
    this.description,
    required this.stars,
    this.language,
    required this.updatedAt,
  });

  final String name;
  final String? description;
  final int stars;
  final String? language;
  final DateTime updatedAt;

  factory GithubRepository.fromJson(Map<String, dynamic> json) => GithubRepository(
    name: json['name'] as String? ?? 'Unnamed repository',
    description: json['description'] as String?,
    stars: json['stargazers_count'] as int? ?? 0,
    language: json['language'] as String?,
    updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ?? DateTime(1970),
  );

  String get updatedLabel => DateFormat('MMM d, yyyy').format(updatedAt.toLocal());
}
