import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_explorer/features/repositories/data/github_api.dart';
import 'package:github_explorer/features/repositories/models/github_user.dart';
import 'package:github_explorer/features/search/models/github_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final githubApiProvider = Provider<GithubApi>((ref) => GithubApi());
final recentSearchesProvider =
    StateNotifierProvider<RecentSearchesNotifier, List<String>>(
        (ref) => RecentSearchesNotifier());

class RecentSearchesNotifier extends StateNotifier<List<String>> {
  RecentSearchesNotifier() : super(const []) {
    _load();
  }

  static const _key = 'recent_searches';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getStringList(_key) ?? const [];
  }

  Future<void> add(String username) async {
    final normalized = username.trim();
    if (normalized.isEmpty) return;
    state = [
      normalized,
      ...state.where((value) => value.toLowerCase() != normalized.toLowerCase())
    ].take(5).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, state);
  }
}

final profileProvider = FutureProvider.autoDispose
    .family<GithubUser, String>((ref, username) async {
  return ref.read(githubApiProvider).fetchUser(username);
});

final repositoriesProvider = FutureProvider.autoDispose
    .family<List<GithubRepository>, String>((ref, username) async {
  return ref.read(githubApiProvider).fetchRepositories(username);
});

enum RepositorySort { stars, recentlyUpdated }

final repositorySortProvider =
    StateProvider<RepositorySort>((ref) => RepositorySort.stars);
