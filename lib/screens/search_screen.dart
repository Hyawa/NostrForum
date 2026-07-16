import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/nostr_provider.dart';
import '../widgets/topic_card.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';
import '../models/topic.dart';
import '../models/user_profile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Use a post frame callback to set initial text if exists
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.text = ref.read(searchQueryProvider);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Search Bar
          SliverAppBar(
            floating: true,
            pinned: true,
            title: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => ref.read(searchQueryProvider.notifier).state = val,
                decoration: InputDecoration(
                  hintText: 'Buscar #tags, pessoas ou tópicos...',
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  border: InputBorder.none,
                  icon: const Icon(Icons.search, size: 20),
                  suffixIcon: query.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(searchQueryProvider.notifier).state = "";
                        },
                      )
                    : null,
                ),
              ),
            ),
          ),

          // Content
          if (query.isEmpty) ...[
            _buildDiscoverySection(theme),
          ] else ...[
            _buildSearchResultsSection(theme),
          ],
        ],
      ),
    );
  }

  Widget _buildDiscoverySection(ThemeData theme) {
    return SliverList(
      delegate: SliverChildListDelegate([
        // Trending Tags
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Text(
            'TÓPICOS/# EM ALTA',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(
          height: 50,
          child: Consumer(
            builder: (context, ref, child) {
              final tagsAsync = ref.watch(trendingTagsProvider);
              return tagsAsync.when(
                data: (tags) => ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: tags.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ActionChip(
                      label: Text(tags[index]),
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      onPressed: () {
                        _searchController.text = tags[index];
                        ref.read(searchQueryProvider.notifier).state = tags[index];
                      },
                    ),
                  ),
                ),
                loading: () => const Center(child: LoadingIndicator()),
                error: (e, s) => const SizedBox.shrink(),
              );
            },
          ),
        ),

        // Trending Posts
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text(
            'POSTAGENS EM ALTA (24H)',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Consumer(
          builder: (context, ref, child) {
            final postsAsync = ref.watch(trendingPostsProvider);
            return postsAsync.when(
              data: (posts) => Column(
                children: posts.map((post) => TopicCard(
                  topic: post,
                  onTap: () => context.push('/topic/${post.id}'),
                )).toList(),
              ),
              loading: () => const LoadingIndicator(),
              error: (e, s) => ErrorMessage(message: e.toString()),
            );
          },
        ),
      ]),
    );
  }

  Widget _buildSearchResultsSection(ThemeData theme) {
    final resultsAsync = ref.watch(searchResultsProvider);

    return resultsAsync.when(
      data: (results) {
        final topics = results['topics'] as List<Topic>;
        final users = results['users'] as List<UserProfile>;
        final tags = results['tags'] as List<String>;

        if (topics.isEmpty && users.isEmpty && tags.isEmpty) {
          return SliverFillRemaining(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 80, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3)),
                const SizedBox(height: 16),
                const Text('Nenhum resultado encontrado.', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Tente buscar por outras palavras-chave ou hashtags.'),
              ],
            ),
          );
        }

        return SliverList(
          delegate: SliverChildListDelegate([
            // Tags results
            if (tags.isNotEmpty) ...[
              _buildSectionHeader('TAGS RELACIONADAS', theme),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: tags.map((tag) => ActionChip(
                    label: Text(tag),
                    onPressed: () {
                      _searchController.text = tag;
                      ref.read(searchQueryProvider.notifier).state = tag;
                    },
                  )).toList(),
                ),
              ),
            ],

            // Users results
            if (users.isNotEmpty) ...[
              _buildSectionHeader('PESSOAS', theme),
              ...users.map((user) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.primaryColor.withOpacity(0.1),
                  child: Text(user.name[0].toUpperCase(), style: TextStyle(color: theme.primaryColor)),
                ),
                title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(user.about ?? 'Usuário Nostr'),
                trailing: ElevatedButton(
                  onPressed: () {}, 
                  style: ElevatedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Seguir'),
                ),
                onTap: () => context.push('/profile'),
              )),
            ],

            // Posts results
            if (topics.isNotEmpty) ...[
              _buildSectionHeader('POSTAGENS', theme),
              ...topics.map((topic) => TopicCard(
                topic: topic,
                onTap: () => context.push('/topic/${topic.id}'),
              )),
            ],
            const SizedBox(height: 32),
          ]),
        );
      },
      loading: () => const SliverFillRemaining(child: LoadingIndicator()),
      error: (e, s) => SliverFillRemaining(child: ErrorMessage(message: e.toString())),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
