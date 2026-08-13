import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_explorer/features/repositories/presentation/repositories_screen.dart';
import 'package:github_explorer/features/search/presentation/search_screen.dart';

import 'core/theme/app_theme.dart';

void main() => runApp(const ProviderScope(child: GithubExplorerApp()));

class GithubExplorerApp extends StatelessWidget {
  const GithubExplorerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'GitHub Explorer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const SearchScreen(),
        onGenerateRoute: (settings) {
          if (settings.name == '/repositories') {
            return MaterialPageRoute(
                builder: (_) => RepositoriesScreen(
                    username: settings.arguments! as String));
          }
          return null;
        },
      );
}
