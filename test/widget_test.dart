import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/features/repositories/models/github_repository.dart';
import 'package:github_explorer/features/search/models/github_user.dart';


void main() {
  test('GithubUser parses nullable profile fields safely', () {
    final user = GithubUser.fromJson({
      'login': 'octocat',
      'avatar_url': 'https://example.com/a.png',
      'followers': 10,
      'following': 2,
      'public_repos': 4
    });
    expect(user.login, 'octocat');
    expect(user.name, isNull);
    expect(user.publicRepos, 4);
  });

  test('GithubRepository parses repository metadata', () {
    final repository = GithubRepository.fromJson({
      'name': 'hello-world',
      'description': 'A demo',
      'stargazers_count': 12,
      'language': 'Dart',
      'updated_at': '2025-01-02T03:04:05Z'
    });
    expect(repository.name, 'hello-world');
    expect(repository.stars, 12);
    expect(repository.language, 'Dart');
    expect(repository.updatedAt.year, 2025);
  });
}
