import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/nostr_provider.dart';
import '../models/user_profile.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';
import '../widgets/topic_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  TextEditingController? _nameController;
  TextEditingController? _aboutController;
  String _selectedGender = '';
  String _pictureUrl = '';
  String _bannerUrl = '';
  
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController?.dispose();
    _aboutController?.dispose();
    super.dispose();
  }

  void _initializeControllers(UserProfile user) {
    _nameController = TextEditingController(text: user.name);
    _aboutController = TextEditingController(text: user.about);
    _selectedGender = user.gender;
    _pictureUrl = user.picture;
    _bannerUrl = user.banner;
  }

  Future<void> _saveProfile(UserProfile currentUser) async {
    if (_nameController == null || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    
    final updatedProfile = currentUser.copyWith(
      name: _nameController!.text,
      about: _aboutController!.text,
      gender: _selectedGender,
      picture: _pictureUrl,
      banner: _bannerUrl,
    );

    try {
      await ref.read(nostrServiceProvider).updateUserProfile(updatedProfile);
      ref.invalidate(currentUserProvider);
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil atualizado na rede Nostr!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return userAsync.when(
      data: (user) {
        final controller = _nameController;
        if (!_isEditing && (controller == null || controller.text != user.name)) {
             _initializeControllers(user);
        }
        
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildSliverAppBar(user, theme),
              SliverToBoxAdapter(
                child: _isEditing ? _buildEditForm(user, theme) : _buildProfileInfo(user, theme),
              ),
              if (!_isEditing) ...[
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      labelColor: theme.primaryColor,
                      unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                      indicatorColor: theme.primaryColor,
                      tabs: const [
                        Tab(text: 'Postagens'),
                        Tab(text: 'Tags Favoritas'),
                      ],
                    ),
                  ),
                ),
                _buildActivityList(user),
              ],
            ],
          ),
          floatingActionButton: !_isEditing 
            ? FloatingActionButton.extended(
                onPressed: () => setState(() => _isEditing = true),
                icon: const Icon(Icons.edit),
                label: const Text('Editar Perfil'),
              )
            : null,
        );
      },
      loading: () => const Scaffold(body: LoadingIndicator()),
      error: (err, stack) => Scaffold(body: ErrorMessage(message: err.toString())),
    );
  }

  Widget _buildSliverAppBar(UserProfile user, ThemeData theme) {
    return SliverAppBar(
      expandedHeight: 200.0,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Banner
            _bannerUrl.isNotEmpty
                ? Image.network(_bannerUrl, fit: BoxFit.cover)
                : Container(color: theme.primaryColor.withOpacity(0.2)),
            
            if (_isEditing)
              Positioned(
                right: 16,
                top: 40,
                child: IconButton.filled(
                  icon: const Icon(Icons.camera_alt),
                  onPressed: () {
                    // Mock image selection
                    setState(() => _bannerUrl = "https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe");
                  },
                ),
              ),

            // Profile Picture
            Align(
              alignment: Alignment.bottomCenter,
              child: Transform.translate(
                offset: const Offset(0, 40),
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 64,
                      backgroundColor: theme.colorScheme.surface,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage: _pictureUrl.isNotEmpty ? NetworkImage(_pictureUrl) : null,
                        child: _pictureUrl.isEmpty ? Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 40)) : null,
                      ),
                    ),
                    if (_isEditing)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          backgroundColor: theme.primaryColor,
                          radius: 20,
                          child: IconButton(
                            icon: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                            onPressed: () {
                              setState(() => _pictureUrl = "https://api.dicebear.com/7.x/avataaars/svg?seed=Nostr");
                            },
                          ),
                        ),
                      ),
                    if (_isEditing && _pictureUrl.isNotEmpty)
                      Positioned(
                        left: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          backgroundColor: Colors.red,
                          radius: 20,
                          child: IconButton(
                            icon: const Icon(Icons.delete, size: 20, color: Colors.white),
                            onPressed: () => setState(() => _pictureUrl = ""),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfo(UserProfile user, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(user.name, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              if (user.gender.isNotEmpty) ...[
                const SizedBox(width: 8),
                Icon(
                  user.gender == 'Homem' ? Icons.male : (user.gender == 'Mulher' ? Icons.female : Icons.person_outline),
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(user.about, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          _buildKeyField(user.pubkey, theme),
        ],
      ),
    );
  }

  Widget _buildKeyField(String pubkey, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.vpn_key, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              pubkey,
              style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 16),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: pubkey));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chave copiada!')));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm(UserProfile user, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('EDITAR IDENTIDADE', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nickname', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Informe um nome' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _aboutController,
              decoration: const InputDecoration(
                labelText: 'Bio/Sobre', 
                border: OutlineInputBorder(),
                helperText: 'Fale um pouco sobre você',
              ),
              maxLines: 3,
              maxLength: 150,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedGender.isEmpty ? null : _selectedGender,
              decoration: const InputDecoration(labelText: 'Gênero', border: OutlineInputBorder()),
              items: ['Homem', 'Mulher', 'Outro', 'Prefiro não dizer']
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedGender = val ?? ''),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _isEditing = false),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : () => _saveProfile(user),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: _isSaving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Salvar Mudanças'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityList(UserProfile user) {
    return SliverFillRemaining(
      child: TabBarView(
        controller: _tabController,
        children: [
          // Posts tab
          Consumer(
            builder: (context, ref, child) {
              final postsAsync = ref.watch(userTopicsProvider(user.pubkey));
              return postsAsync.when(
                data: (posts) => ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: posts.length,
                  itemBuilder: (context, index) => TopicCard(
                    topic: posts[index],
                    onTap: () => context.push('/topic/${posts[index].id}'),
                  ),
                ),
                loading: () => const LoadingIndicator(),
                error: (e, s) => ErrorMessage(message: e.toString()),
              );
            },
          ),
          // Tags tab (mock)
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                children: ['#bitcon', '#flutter', '#nostr', '#tecnologia']
                    .map((tag) => Chip(label: Text(tag)))
                    .toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
