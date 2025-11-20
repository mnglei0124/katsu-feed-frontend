import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../models/post.dart';
import '../services/user_service.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';
import '../widgets/post_card.dart';
import '../services/websocket_service.dart';

final userProfileProvider = FutureProvider.family<User, String>((
  ref,
  userId,
) async {
  return await ref.read(userServiceProvider).fetchUserProfile(userId);
});

final userPostsProvider = FutureProvider.family<List<Post>, String>((
  ref,
  userId,
) async {
  return ref.read(postServiceProvider).fetchPostsByUserId(userId);
});

class ProfilePage extends ConsumerStatefulWidget {
  final String userId;

  const ProfilePage({super.key, required this.userId});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void initState() {
    super.initState();
    // Listen for WebSocket events for user follows
    ref.read(websocketServiceProvider).listen('userFollowed', (data) {
      if (data['followedId'] == widget.userId) {
        // Invalidate the userProfileProvider to refetch user data (including follower count)
        ref.invalidate(userProfileProvider(widget.userId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'User ${data['followerId']} followed ${data['followedId']}!',
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProfileAsyncValue = ref.watch(userProfileProvider(widget.userId));
    final userPostsAsyncValue = ref.watch(userPostsProvider(widget.userId));

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: userProfileAsyncValue.when(
        data: (user) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: user.avatarUrl != null
                      ? NetworkImage(user.avatarUrl!)
                      : null,
                  child: user.avatarUrl == null
                      ? const Icon(Icons.person, size: 60)
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  user.username,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(user.email, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: const [
                        Text('0'), // TODO: Fetch actual follower count
                        Text('Followers'),
                      ],
                    ),
                    Column(
                      children: const [
                        Text('0'), // TODO: Fetch actual following count
                        Text('Following'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Posts', style: Theme.of(context).textTheme.headlineSmall),
                const Divider(),
                userPostsAsyncValue.when(
                  data: (posts) {
                    if (posts.isEmpty) {
                      return const Text('No posts yet.');
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return PostCard(post: post);
                      },
                    );
                  },
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stack) =>
                      Text('Error loading posts: ${error.toString()}'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Error loading profile: ${error.toString()}')),
      ),
    );
  }
}
