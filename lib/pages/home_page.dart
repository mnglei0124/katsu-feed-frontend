import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/post_card.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';
import './create_post_page.dart';
import '../services/websocket_service.dart';

final postsProvider = FutureProvider((ref) async {
  return ref.read(postServiceProvider).fetchPosts();
});

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    // Listen for WebSocket events
    ref.read(websocketServiceProvider).listen('postLiked', (data) {
      // Invalidate the postsProvider to refetch posts and update the UI
      ref.invalidate(postsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Post ${data['postId']} liked!')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final postsAsyncValue = ref.watch(postsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KatsuFeed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
            },
          ),
        ],
      ),
      body: postsAsyncValue.when(
        data: (posts) {
          if (posts.isEmpty) {
            return const Center(child: Text('No posts yet. Be the first to post!'));
          }
          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return PostCard(post: post);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: ${error.toString()}')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/create-post');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
