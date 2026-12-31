
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://pqqzgtuvesgaqhhirwry.supabase.co';
const supabaseKey =
    'sb_publishable_bejARWDYnmpk8jIwCEUDog_MDhP6cKi';

final supabase = Supabase.instance.client;

const navy = Color(0xFF111827);
const blue = Color(0xFF2563EB);
const teal = Color(0xFF14B8A6);
const background = Color(0xFFF5F7FB);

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
        ),
        textTheme: GoogleFonts.manropeTextTheme(
          ThemeData.light().textTheme,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: navy,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

InputDecoration fieldDecoration(String label) {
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

void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text)),
  );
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
  final email = TextEditingController();
  final password = TextEditingController();
  final fullName = TextEditingController();

  bool registering = false;
  bool loading = false;

  Future<void> authenticate() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      message(context, 'Enter your email and password.');
      return;
    }

    setState(() => loading = true);

    try {
      if (registering) {
        await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {'full_name': fullName.text.trim()},
        );

        if (mounted) {
          message(
            context,
            'Account created. Check your email if verification is required.',
          );
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on AuthException catch (e) {
      if (mounted) message(context, e.message);
    } catch (e) {
      if (mounted) message(context, 'Unable to complete your request.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    fullName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [blue, teal],
                    ),
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: const Icon(
                    Icons.waves_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'PLIXWAVE',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Connect. Discover. Learn. Grow.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 42),
                Text(
                  registering ? 'Join the world.' : 'Welcome back.',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 23),
                if (registering) ...[
                  TextField(
                    controller: fullName,
                    decoration: fieldDecoration('Full name'),
                  ),
                  const SizedBox(height: 14),
                ],
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: fieldDecoration('Email address'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: fieldDecoration('Password'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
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
                            registering ? 'Create account' : 'Sign in',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: TextButton(
                    onPressed: () {
                      setState(() => registering = !registering);
                    },
                    child: Text(
                      registering
                          ? 'Already registered? Sign in'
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

// MAIN NAVIGATION

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selected = 0;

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
        index: selected,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) {
          setState(() => selected = value);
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
            label: 'Discover',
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

// HOME FEED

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PLIXWAVE',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.3,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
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
                const SizedBox(width: 12),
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
            padding: const EdgeInsets.symmetric(horizontal: 19),
            child: Row(
              children: [
                Text(
                  growMode ? 'Ideas that move you forward' : 'Your world, live',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: navy,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => setState(() {}),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: loadPosts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('Could not load feed: ${snapshot.error}'),
                    ),
                  );
                }

                final posts = snapshot.data ?? [];

                if (posts.isEmpty) {
                  return const EmptyFeed();
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() {});
                  },
                  child: ListView.builder(
                    itemCount: posts.length,
                    padding: const EdgeInsets.only(bottom: 20),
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
  VoidCallback action,
) {
  return GestureDetector(
    onTap: action,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: active ? blue : Colors.white,
        borderRadius: BorderRadius.circular(13),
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
              fontWeight: FontWeight.w800,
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
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.public_rounded,
              size: 62,
              color: blue,
            ),
            const SizedBox(height: 17),
            const Text(
              'Your world starts here.',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: navy,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Share an idea, a story or something worth learning.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

// POSTS, LIKES AND COMMENTS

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
      if (mounted) message(context, 'Reaction failed: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final author = (widget.post['author_id'] ?? '').toString();
    final content = (widget.post['content'] ?? '').toString();

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.fromLTRB(14, 5, 14, 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: Color(0xFFE8ECF2)),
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
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: navy,
                        ),
                      ),
                      Text(
                        author.length > 12
                            ? '${author.substring(0, 8)}...'
                            : author,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz),
              ],
            ),
            const SizedBox(height: 17),
            Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: navy,
              ),
            ),
            const Divider(height: 28),
            Row(
              children: [
                TextButton.icon(
                  onPressed: busy ? null : toggleLike,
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
                  icon: const Icon(Icons.chat_bubble_outline, color: navy),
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
      message(context, 'Write something before publishing.');
      return;
    }

    setState(() => posting = true);

    try {
      await supabase.from('posts').insert({
        'author_id': user.id,
        'content': controller.text.trim(),
        'post_type': 'discussion',
      });

      controller.clear();

      if (mounted) {
        message(context, 'Your post has been published!');
      }
    } catch (e) {
      if (mounted) {
        message(context, 'Post could not be published: $e');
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
          style: TextStyle(fontWeight: FontWeight.w800),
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
                hintText: 'What is happening in your world?',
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
              height: 53,
              width: double.infinity,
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
      if (mounted) message(context, 'Comment failed: $e');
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
      appBar: AppBar(title: const Text('Comments')),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: loadComments(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load comments: ${snapshot.error}'),
                  );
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
                      title: const Text('PLIXWAVE MEMBER'),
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
                      decoration: fieldDecoration('Write a comment'),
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

// VISUAL WORLD DISCOVERY

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  static const topics = [
    (
      'Technology',
      'Innovation, AI and the digital future',
      'https://images.unsplash.com/photo-1518770660439-4636190af475?w=900',
      Icons.memory,
    ),
    (
      'Business',
      'Ideas, markets and entrepreneurship',
      'https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=900',
      Icons.business_center,
    ),
    (
      'Education',
      'Knowledge, skills and opportunities',
      'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?w=900',
      Icons.school,
    ),
    (
      'World and culture',
      'People, places and global stories',
      'https://images.unsplash.com/photo-1497250681960-ef046c08a56e?w=900',
      Icons.public,
    ),
    (
      'Science',
      'Discoveries and new possibilities',
      'https://images.unsplash.com/photo-1532094349884-543bc11b234d?w=900',
      Icons.science,
    ),
    (
      'Creativity',
      'Art, entertainment and inspiration',
      'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=900',
      Icons.palette,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Discover',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: fieldDecoration('Search the world'),
          ),
          const SizedBox(height: 23),
          const Text(
            'Explore the world',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: navy,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Discover ideas, people and subjects shaping our world.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 19),
          ...topics.map(
            (topic) => Container(
              height: 145,
              margin: const EdgeInsets.only(bottom: 15),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: navy,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    topic.$3,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) {
                      return Container(
                        color: navy,
                        child: const Icon(
                          Icons.public,
                          color: Colors.white54,
                          size: 50,
                        ),
                      );
                    },
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          Colors.black.withValues(alpha: 0.05),
                          Colors.black.withValues(alpha: 0.82),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Icon(topic.$4, color: Colors.white, size: 20),
                            const SizedBox(width: 9),
                            Text(
                              topic.$1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 19,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          topic.$2,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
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
          style: TextStyle(fontWeight: FontWeight.w800),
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
              child: Text('Communities will appear here.'),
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
                subtitle: Text(community['description'] ?? ''),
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
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await supabase.auth.signOut();
            },
            icon: const Icon(Icons.logout),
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
                radius: 43,
                backgroundColor: Color(0xFFE5EDFF),
                child: Icon(
                  Icons.person,
                  size: 46,
                  color: blue,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'PLIXWAVE MEMBER',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                user?.email ?? '',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 25),
              const Text(
                'Your profile and personal activity will grow '
                'as we build the PLIXWAVE experience.',
                textAlign: TextAlign.center,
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
