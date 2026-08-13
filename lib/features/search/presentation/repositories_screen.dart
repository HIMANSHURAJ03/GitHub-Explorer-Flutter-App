import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers.dart';
import '../models/github_repository.dart';

class RepositoriesScreen extends ConsumerWidget {
  const RepositoriesScreen({super.key, required this.username});

  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(repositoriesProvider(username));
    final sort = ref.watch(repositorySortProvider);
    return Scaffold(
      appBar: AppBar(
          title: Text('$username\'s repositories',
              style: const TextStyle(fontWeight: FontWeight.w800)),
          backgroundColor: Colors.transparent),
      body: result.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
            child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.cloud_off_rounded,
                      size: 48, color: Colors.deepOrange),
                  const SizedBox(height: 12),
                  Text(
                      error.toString().replaceFirst('GithubApiException: ', ''),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                      onPressed: () =>
                          ref.invalidate(repositoriesProvider(username)),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try again'))
                ]))),
        data: (repositories) {
          final sorted = [...repositories]..sort((a, b) =>
              sort == RepositorySort.stars
                  ? b.stars.compareTo(a.stars)
                  : b.updatedAt.compareTo(a.updatedAt));
          return RefreshIndicator(
              onRefresh: () async =>
                  ref.invalidate(repositoriesProvider(username)),
              child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    _SortToggle(
                        sort: sort,
                        onChanged: (value) => ref
                            .read(repositorySortProvider.notifier)
                            .state = value),
                    const SizedBox(height: 18),
                    if (sorted.isEmpty) const _NoRepos(),
                    for (final repo in sorted)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _RepositoryCard(repository: repo)),
                  ]));
        },
      ),
    );
  }
}

class _SortToggle extends StatelessWidget {
  const _SortToggle({required this.sort, required this.onChanged});

  final RepositorySort sort;
  final ValueChanged<RepositorySort> onChanged;

  @override
  Widget build(BuildContext context) =>
      SegmentedButton<RepositorySort>(segments: const [
        ButtonSegment(
            value: RepositorySort.stars,
            icon: Icon(Icons.star_rounded),
            label: Text('Stars')),
        ButtonSegment(
            value: RepositorySort.recentlyUpdated,
            icon: Icon(Icons.update_rounded),
            label: Text('Recently updated'))
      ], selected: {
        sort
      }, onSelectionChanged: (value) => onChanged(value.first));
}

class _NoRepos extends StatelessWidget {
  const _NoRepos();

  @override
  Widget build(BuildContext context) => const Padding(
      padding: EdgeInsets.all(40),
      child: Center(child: Text('No public repositories found.')));
}

class _RepositoryCard extends StatelessWidget {
  const _RepositoryCard({required this.repository});

  final GithubRepository repository;

  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Text(repository.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 17))),
              const SizedBox(width: 10),
              const Icon(Icons.bookmark_border_rounded,
                  color: Color(0xFF635BFF))
            ]),
            const SizedBox(height: 8),
            Text(
                repository.description?.trim().isNotEmpty == true
                    ? repository.description!
                    : 'No description provided.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade700, height: 1.35)),
            const SizedBox(height: 16),
            Wrap(spacing: 16, runSpacing: 8, children: [
              if (repository.language != null)
                _Meta(icon: Icons.circle, label: repository.language!),
              _Meta(
                  icon: Icons.star_rounded, label: '${repository.stars} stars'),
              _Meta(icon: Icons.update_rounded, label: repository.updatedLabel)
            ])
          ])));
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: const Color(0xFF635BFF)),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700))
      ]);
}
