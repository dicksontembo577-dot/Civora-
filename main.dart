import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl =
    'https://pqqzgtuvesgaqhhirwry.supabase.co';

const String supabaseKey =
    'sb_publishable_bejARWDYnmpk8jIwCEUDog_MDhP6cKi';

final supabase = Supabase.instance.client;

const Color navy = Color(0xFF111827);
const Color blue = Color(0xFF2563EB);
const Color teal = Color(0xFF14B8A6);
const Color background = Color(0xFFF8FAFC);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );

  runApp(const PlixWaveApp());
}

class PlixWaveApp extends StatelessWidget {
  const PlixWaveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PLIXWAVE',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: blue,
          secondary: teal,
          surface: Colors.white,
        ),
        textTheme: GoogleFonts.interTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: navy,
          elevation: 0,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// AUTHENTICATION

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (supabase.auth.currentSession != null ||
            snapshot.data?.session != null) {
          return const MainNavigation();
        }
        return const LoginPage();
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  bool isRegistering = false;
  bool loading = false;

  Future<void> authenticate() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showMessage('Enter your email and password.');
      return;
    }

    setState(() => loading = true);

    try {
      if (isRegistering) {
        await supabase.auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text,
          data: {
            'full_name': nameController.text.trim(),
          },
        );

        showMessage(
          'Account created. Check your email if verification is required.',
        );
      } else {
        await supabase.auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      }
    } on AuthException catch (e) {
      showMessage(e.message);
    } catch (e) {
      showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 66,
                  width: 66,
                  decoration: BoxDecoration(
                    color: blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.waves_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'PLIXWAVE',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                    color: navy,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Connect. Discover. Learn. Grow.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 38),
                Text(
                  isRegistering ? 'Create your account' : 'Welcome back',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 20),
                if (isRegistering) ...[
                  TextField(
                    controller: nameController,
                    decoration: inputDecoration('Full name'),
                  ),
                  const SizedBox(height: 14),
                ],
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: inputDecoration('Email address'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: inputDecoration('Password'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 53,
                  child: FilledButton(
                    onPressed: loading ? null : authenticate,
                    style: FilledButton.styleFrom(
                      backgroundColor: blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            isRegistering ? 'Create account' : 'Sign in',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: TextButton(
                    onPressed: () {
                      setState(() => isRegistering = !isRegistering);
                    },
                    child: Text(
                      isRegistering
                          ? 'Already have an account? Sign in'
                          : 'New to PLIXWAVE? Create an account',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration inputDecoration(String label) {
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );
}

// MAIN NAVIGATION

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  final pages = const [
    HomePage(),
    ExplorePage(),
    CreatePostPage(),
    CommunitiesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        backgroundColor: Colors.white,
        indicatorColor: blue.withValues(alpha: 0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: blue),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle, color: blue),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Communities',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// HOME AND SOCIAL FEED

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool growMode = false;

  Future<List<Map<String, dynamic>>> loadPosts() async {
    final result = await supabase
        .from('posts')
        .select('id, author_id, content, post_type, created_at')
        .order('created_at', ascending: false)
        .limit(50);

    return List<Map<String, dynamic>>.from(result);
  }

  Future<void> refresh() async {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PLIXWAVE',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
            color: navy,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: modeButton(
                    'VIBE',
                    Icons.play_circle_outline,
                    !growMode,
                    () => setState(() => growMode = false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: modeButton(
                    'GROW',
                    Icons.lightbulb_outline,
                    growMode,
                    () => setState(() => growMode = true),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Text(
                  growMode ? 'Learn something today' : 'Your world, live',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: navy,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: refresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: loadPosts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'We could not load the feed.\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final posts = snapshot.data ?? [];

                if (posts.isEmpty) {
                  return const EmptyFeed();
                }

                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: posts.length,
                    itemBuilder: (context, index) {
                      return PostCard(post: posts[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

Widget modeButton(
  String label,
  IconData icon,
  bool active,
  VoidCallback onTap,
) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: active ? blue : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active ? blue : Colors.black12,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: active ? Colors.white : navy,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : navy,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}

class EmptyFeed extends StatelessWidget {
  const EmptyFeed({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.waves_rounded,
              size: 65,
              color: blue,
            ),
            const SizedBox(height: 18),
            const Text(
              'Your PLIXWAVE starts here.',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Be among the first to share an idea, '
              'a story or something worth learning.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

// POST CARD, REACTIONS AND COMMENTS

class PostCard extends StatefulWidget {
  final Map<String, dynamic> post;

  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool liked = false;
  bool busy = false;

  Future<void> toggleLike() async {
    final user = supabase.auth.currentUser;
    if (user == null || busy) return;

    setState(() => busy = true);

    try {
      final existing = await supabase
          .from('reactions')
          .select('id')
          .eq('post_id', widget.post['id'])
          .eq('user_id', user.id)
          .limit(1);

      if (existing.isNotEmpty) {
        await supabase
            .from('reactions')
            .delete()
            .eq('post_id', widget.post['id'])
            .eq('user_id', user.id);
        liked = false;
      } else {
        await supabase.from('reactions').insert({
          'post_id': widget.post['id'],
          'user_id': user.id,
          'reaction_type': 'like',
        });
        liked = true;
      }

      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update reaction: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final author = (widget.post['author_id'] ?? '').toString();
    final content = (widget.post['content'] ?? '').toString();

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.fromLTRB(14, 5, 14, 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: Color(0xFFEAEFF4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE5EDFF),
                  child: Icon(Icons.person, color: blue),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PLIXWAVE MEMBER',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: navy,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        author.length > 12
                            ? '${author.substring(0, 8)}...'
                            : author,
                        style: const TextStyle(
                          color: Colors.black45,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: navy,
              ),
            ),
            const Divider(height: 28),
            Row(
              children: [
                TextButton.icon(
                  onPressed: toggleLike,
                  icon: Icon(
                    liked ? Icons.favorite : Icons.favorite_border,
                    color: liked ? Colors.red : navy,
                  ),
                  label: const Text('Like'),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CommentsPage(
                          postId: widget.post['id'],
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.chat_bubble_outline,
                    color: navy,
                  ),
                  label: const Text('Comment'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// CREATE POST

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final controller = TextEditingController();
  bool posting = false;

  Future<void> publish() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    if (controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something first.')),
      );
      return;
    }

    setState(() => posting = true);

    try {
      await supabase.from('posts').insert({
        'author_id': user.id,
        'content': controller.text.trim(),
        'post_type': 'text',
      });

      controller.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your post has been published.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Post could not be published: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => posting = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create a post',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            TextField(
              controller: controller,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: 'What would you like to share with the world?',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: posting ? null : publish,
                icon: const Icon(Icons.send),
                label: Text(posting ? 'Publishing...' : 'Publish'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// COMMENTS

class CommentsPage extends StatefulWidget {
  final dynamic postId;

  const CommentsPage({super.key, required this.postId});

  @override
  State<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends State<CommentsPage> {
  final controller = TextEditingController();

  Future<List<Map<String, dynamic>>> loadComments() async {
    final result = await supabase
        .from('comments')
        .select('id, author_id, content, created_at')
        .eq('post_id', widget.postId)
        .order('created_at');

    return List<Map<String, dynamic>>.from(result);
  }

  Future<void> sendComment() async {
    final user = supabase.auth.currentUser;
    if (user == null || controller.text.trim().isEmpty) return;

    try {
      await supabase.from('comments').insert({
        'post_id': widget.postId,
        'author_id': user.id,
        'content': controller.text.trim(),
      });

      controller.clear();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Comment failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Comments')),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: loadComments(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Could not load comments: ${snapshot.error}'));
                }

                final comments = snapshot.data ?? [];

                if (comments.isEmpty) {
                  return const Center(child: Text('No comments yet.'));
                }

                return ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person),
                      ),
                      title: Text(
                        (comment['author_id'] ?? 'Member').toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(comment['content'] ?? ''),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: inputDecoration('Write a comment'),
                    ),
                  ),
                  IconButton(
                    onPressed: sendComment,
                    icon: const Icon(Icons.send, color: blue),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// EXPLORE

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final topics = [
      ('Trending conversations', Icons.trending_up),
      ('Learning and skills', Icons.school_outlined),
      ('Business and ideas', Icons.business_center_outlined),
      ('Technology and innovation', Icons.memory),
      ('Culture and entertainment', Icons.movie_outlined),
      ('Global communities', Icons.public),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Discover',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: inputDecoration('Search PLIXWAVE'),
          ),
          const SizedBox(height: 20),
          const Text(
            'Explore the world',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 12),
          ...topics.map(
            (topic) => Card(
              elevation: 0,
              color: Colors.white,
              child: ListTile(
                leading: Icon(topic.$2, color: blue),
                title: Text(topic.$1),
                trailing: const Icon(Icons.arrow_forward_ios, size: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// COMMUNITIES

class CommunitiesPage extends StatelessWidget {
  const CommunitiesPage({super.key});

  Future<List<Map<String, dynamic>>> loadCommunities() async {
    final result = await supabase
        .from('communities')
        .select('id, name, description, created_at')
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Communities',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: loadCommunities(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load communities: ${snapshot.error}'),
            );
          }

          final communities = snapshot.data ?? [];

          if (communities.isEmpty) {
            return const Center(
              child: Text('Your communities will appear here.'),
            );
          }

          return ListView.builder(
            itemCount: communities.length,
            itemBuilder: (context, index) {
              final community = communities[index];

              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE5EDFF),
                  child: Icon(Icons.groups, color: blue),
                ),
                title: Text(community['name'] ?? 'Community'),
                subtitle: Text(
                  community['description'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// PROFILE

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Your profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await supabase.auth.signOut();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFE5EDFF),
                child: Icon(
                  Icons.person,
                  size: 45,
                  color: blue,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'PLIXWAVE MEMBER',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                user?.email ?? 'No account information',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 25),
              const Text(
                'Your profile, posts and personal activity '
                'will grow here as we develop PLIXWAVE.',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 25),
              OutlinedButton.icon(
                onPressed: () async {
                  await supabase.auth.signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
