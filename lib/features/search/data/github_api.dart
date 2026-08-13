import 'package:dio/dio.dart';
import 'package:github_explorer/features/repositories/models/github_repository.dart';


import '../models/github_user.dart';

class GithubApiException implements Exception {
  const GithubApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GithubApi {
  GithubApi({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://api.github.com',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
              headers: {'Accept': 'application/vnd.github+json'},
            ));

  final Dio _dio;

  Future<GithubUser> fetchUser(String username) async {
    try {
      final response =
          await _dio.get('/users/${Uri.encodeComponent(username)}');
      return GithubUser.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      throw GithubApiException(
          _message(error, 'Could not load this GitHub profile.'));
    }
  }

  Future<List<GithubRepository>> fetchRepositories(String username) async {
    try {
      final response = await _dio.get(
          '/users/${Uri.encodeComponent(username)}/repos',
          queryParameters: {
            'per_page': 100,
            'sort': 'updated',
            'direction': 'desc',
          });
      final data = response.data as List<dynamic>;
      return data
          .map(
              (item) => GithubRepository.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw GithubApiException(_message(error, 'Could not load repositories.'));
    }
  }

  String _message(DioException error, String fallback) {
    if (error.response?.statusCode == 404) return 'GitHub user not found.';
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Network error. Check your connection and try again.';
    }
    return fallback;
  }
}
