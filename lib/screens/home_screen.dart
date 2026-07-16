import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/nostr_provider.dart';
import '../widgets/topic_card.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/left_sidebar.dart';
import '../widgets/right_sidebar.dart';
import '../providers/app_state_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topicsAsyncValue = ref.watch(topicsProvider);
    final isSidebarOpen = ref.watch(sidebarProvider);

    return Scaffold(
      appBar: CustomAppBar(
        onMenuPressed: () {
          final isLargeScreen = MediaQuery.of(context).size.width >= 900;
          if (isLargeScreen) {
            ref.read(sidebarProvider.notifier).state = !isSidebarOpen;
          } else {
            Scaffold.of(context).openDrawer();
          }
        },
      ),
      drawer: LayoutBuilder(
        builder: (context, constraints) {
          // Only show drawer on small screens
          if (MediaQuery.of(context).size.width >= 900) {
            return const SizedBox.shrink(); 
          }
          return Drawer(
            child: Column(
              children: const [
                Expanded(child: LeftSidebar()),
                Divider(height: 1),
                SizedBox(height: 320, child: RightSidebar()),
              ],
            ),
          );
        },
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth >= 900;
          final isMediumScreen = constraints.maxWidth >= 600 && constraints.maxWidth < 900;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLargeScreen && isSidebarOpen)
                const LeftSidebar(),
              
              if (isLargeScreen && isSidebarOpen)
                const VerticalDivider(width: 1),

              Expanded(
                child: Column(
                  children: [
                    // Feed Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
                      ),
                      child: Row(
                        children: [
                          const Text(
                            "Feed Principal",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          const Text("Ordenar por: ", style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          DropdownButton<String>(
                            value: 'Mais novos',
                            isDense: true,
                            underline: const SizedBox(),
                            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface),
                            items: <String>['Mais novos', 'Em alta', 'Polêmicos']
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              // Reordenação na UI seria aplicada aqui
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: topicsAsyncValue.when(
                        data: (topics) {
                          if (topics.isEmpty) {
                            return const Center(child: Text("Nenhum tópico encontrado."));
                          }
                          return RefreshIndicator(
                            color: Theme.of(context).primaryColor,
                            onRefresh: () async {
                              // Aqui estaria a integração com eventos Nostr (NIP-01) para buscar novos posts
                              ref.invalidate(topicsProvider);
                            },
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: topics.length,
                              itemBuilder: (context, index) {
                                final topic = topics[index];
                                return TopicCard(
                                  topic: topic,
                                  onTap: () => context.push('/topic/${topic.id}'),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const LoadingIndicator(),
                        error: (error, stack) => ErrorMessage(
                          message: error.toString(),
                          onRetry: () => ref.invalidate(topicsProvider),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (isLargeScreen || isMediumScreen)
                const VerticalDivider(width: 1),

              if (isLargeScreen || isMediumScreen)
                const RightSidebar(),
            ],
          );
        },
      ),
      // Mobile floating action button as fallback or specific action
      floatingActionButton: MediaQuery.of(context).size.width <= 400 
          ? FloatingActionButton(
              onPressed: () => context.push('/new-topic'),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              tooltip: 'Novo Tópico',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
