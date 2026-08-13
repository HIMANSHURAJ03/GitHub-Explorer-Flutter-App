import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_explorer/features/repositories/models/github_user.dart';
import 'package:github_explorer/providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String? _submitted;

  void _search([String? value]) {
    final username = (value ?? _controller.text).trim();
    if (username.isEmpty) return;
    _controller.text = username;
    setState(() => _submitted = username);
    ref.read(recentSearchesProvider.notifier).add(username);
  }

  @override
  Widget build(BuildContext context) {
    final result =
        _submitted == null ? null : ref.watch(profileProvider(_submitted!));
    final recent = ref.watch(recentSearchesProvider);
    return Scaffold(
      appBar: AppBar(
          title: const Text('GitHub Explorer',
              style: TextStyle(fontWeight: FontWeight.w800)),
          centerTitle: false,
          backgroundColor: Colors.transparent),
      body: SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
            Text('Discover developers',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Search GitHub by username and explore their work.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
            const SizedBox(height: 24),
            TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: _search,
                decoration: InputDecoration(
                    hintText: 'e.g. torvalds',
                    prefixIcon: const Icon(Icons.alternate_email_rounded),
                    suffixIcon: IconButton(
                        icon: const Icon(Icons.search_rounded),
                        onPressed: _search))),
            const SizedBox(height: 28),
            if (_submitted == null) ...[
              const _SectionTitle(title: 'Recent searches'),
              const SizedBox(height: 12),
              if (recent.isEmpty) const _EmptyRecent(),
              for (final username in recent)
                ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE8E7FF),
                        child:  Icon(Icons.history_rounded,
                            color: Color(0xFF635BFF))),
                    title: Text(username,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing:
                        const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                    onTap: () => _search(username)),
            ] else
              result!.when(
                loading: () => const _LoadingCard(),
                error: (error, _) => _ErrorCard(
                    message: error
                        .toString()
                        .replaceFirst('GithubApiException: ', ''),
                    onRetry: () {
                      ref.invalidate(profileProvider(_submitted!));
                      setState(() {});
                    }),
                data: (user) => _ProfileCard(
                    user: user,
                    onTap: () => Navigator.pushNamed(context, '/repositories',
                        arguments: user.login)),
              ),
          ])),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(title,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18));
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent();

  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        Icon(Icons.manage_search_rounded,
            size: 38, color: Colors.grey.shade400),
        const SizedBox(height: 8),
        Text('Your last five searches will appear here.',
            style: TextStyle(color: Colors.grey.shade600))
      ]));
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) => const Card(
      child: Padding(
          padding: EdgeInsets.all(28),
          child: Center(child: CircularProgressIndicator())));
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Icon(Icons.cloud_off_rounded,
                size: 42, color: Colors.deepOrange),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'))
          ])));
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user, required this.onTap});

  final GithubUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
      child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      CircleAvatar(
                          radius: 34,
                          backgroundImage: NetworkImage(user.avatarUrl)),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                                user.name?.trim().isNotEmpty == true
                                    ? user.name!
                                    : user.login,
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w800)),
                            Text('@${user.login}',
                                style: TextStyle(color: Colors.grey.shade600))
                          ])),
                      const Icon(Icons.arrow_forward_rounded)
                    ]),
                    const SizedBox(height: 18),
                    Text(
                        user.bio?.trim().isNotEmpty == true
                            ? user.bio!
                            : 'No bio provided.',
                        style: TextStyle(
                            color: Colors.grey.shade700, height: 1.4)),
                    const SizedBox(height: 20),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Stat(label: 'Followers', value: user.followers),
                          _Stat(label: 'Following', value: user.following),
                          _Stat(label: 'Repos', value: user.publicRepos)
                        ])
                  ]))));
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Column(children: [
        Text('$value',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600))
      ]);
}
