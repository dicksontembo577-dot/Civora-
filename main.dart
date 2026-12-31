
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pqqzgtuvesgaqhhirwry.supabase.co',
    anonKey: 'sb_publishable_bejARWDYnmpk8jIwCEUDog_MDhP6cKi'
  );

  runApp(const CivoraApp());
}

const Color civoraNavy = Color(0xFF101C35);
const Color civoraBlue = Color(0xFF2563EB);
const Color civoraBackground = Color(0xFFF4F6FA);

class CivoraApp extends StatelessWidget {
  const CivoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CIVORA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: civoraBlue,
          primary: civoraBlue,
        ),
        scaffoldBackgroundColor: civoraBackground,
        fontFamily: 'Roboto',
      ),
      home: const AuthGate(),
    );
  }
}

// Checks whether the user is logged in.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;

    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session =
            snapshot.data?.session ?? client.auth.currentSession;

        if (session != null) {
          return const CivoraHome();
        }

        return const AuthScreen();
      },
    );
  }
}

// Login and registration screen.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;
  String message = '';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        message = 'Please enter your email and password.';
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        message = 'Your password must have at least 6 characters.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      final auth = Supabase.instance.client.auth;

      if (isLogin) {
        await auth.signInWithPassword(
          email: email,
          password: password,
        );
      } else {
        final response = await auth.signUp(
          email: email,
          password: password,
        );

        if (mounted && response.session == null) {
          setState(() {
            message =
                'Account created. Please check your email to confirm your account.';
          });
        }
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          message = error.message;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          message = 'Something went wrong. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.forum_rounded,
                  size: 65,
                  color: Color(0xFF173B70),
                ),
                const SizedBox(height: 12),
                const Text(
                  'CIVORA',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B70),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Where Ideas Become Influence.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 35),
                Text(
                  isLogin ? 'Welcome Back' : 'Create Your Account',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email address',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (message.isNotEmpty)
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                    ),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF173B70),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            isLogin ? 'LOG IN' : 'CREATE ACCOUNT',
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          setState(() {
                            isLogin = !isLogin;
                            message = '';
                          });
                        },
                  child: Text(
                    isLogin
                        ? "Don't have an account? Sign up"
                        : 'Already have an account? Log in',
                    style: const TextStyle(
                      color: Color(0xFF173B70),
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

// Main CIVORA home screen.
class CivoraHome extends StatefulWidget {
  const CivoraHome({super.key});

  @override
  State<CivoraHome> createState() => _CivoraHomeState();
}

class _CivoraHomeState extends State<CivoraHome> {
  int selectedIndex = 0;

  final List<Map<String, dynamic>> posts = [
    {
      'name': 'CIVORA Community',
      'initial': 'C',
      'category': 'Public Discussion',
      'time': '2 hours ago',
      'text':
          'Welcome to CIVORA — Where Ideas Become Influence. '
          'A space for meaningful conversations, shared knowledge, '
          'and ideas that can shape our communities.',
      'likes': 24,
      'comments': 8,
    },
    {
      'name': 'Community Voices',
      'initial': 'V',
      'category': 'Community Issues',
      'time': '4 hours ago',
      'text':
          'What is one issue in your community that deserves more '
          'attention, and what practical solution would you propose?',
      'likes': 16,
      'comments': 12,
    },
    {
      'name': 'Ideas & Society',
      'initial': 'I',
      'category': 'Ideas',
      'time': 'Yesterday',
      'text':
          'Progress begins when people are willing to exchange ideas '
          'and challenge assumptions respectfully.',
      'likes': 31,
      'comments': 6,
    },
  ];

  final List<bool> likedPosts = [false, false, false];

  void addPost(String text) {
    setState(() {
      posts.insert(0, {
        'name': 'Your Profile',
        'initial': 'Y',
        'category': 'Public Discussion',
        'time': 'Just now',
        'text': text,
        'likes': 0,
        'comments': 0,
      });
      likedPosts.insert(0, false);
      selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      FeedScreen(
        posts: posts,
        likedPosts: likedPosts,
        onLike: (index) {
          setState(() {
            likedPosts[index] = !likedPosts[index];
            posts[index]['likes'] += likedPosts[index] ? 1 : -1;
          });
        },
      ),
      const ExploreScreen(),
      CreateScreen(onPost: addPost),
      const CommunitiesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: civoraNavy,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'C',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'CIVORA',
              style: TextStyle(
                color: civoraNavy,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
            color: civoraNavy,
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
            color: civoraNavy,
          ),
        ],
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Communities',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class FeedScreen extends StatelessWidget {
  final List<Map<String, dynamic>> posts;
  final List<bool> likedPosts;
  final Function(int) onLike;

  const FeedScreen({
    super.key,
    required this.posts,
    required this.likedPosts,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: civoraNavy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Where Ideas Become Influence.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Share ideas. Build knowledge. Shape society.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Public Conversations',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: civoraNavy,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(posts.length, (index) {
          return PostCard(
            post: posts[index],
            liked: likedPosts[index],
            onLike: () => onLike(index),
          );
        }),
      ],
    );
  }
}

class PostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final bool liked;
  final VoidCallback onLike;

  const PostCard({
    super.key,
    required this.post,
    required this.liked,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EAF2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: civoraNavy,
                  child: Text(
                    post['initial'],
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post['name'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: civoraNavy,
                        ),
                      ),
                      Text(
                        '${post['category']} • ${post['time']}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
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
              post['text'],
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const Divider(height: 28),
            Row(
              children: [
                InkWell(
                  onTap: onLike,
                  child: Row(
                    children: [
                      Icon(
                        liked
                            ? Icons.thumb_up
                            : Icons.thumb_up_outlined,
                        color: liked ? civoraBlue : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text('${post['likes']}'),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                const Icon(
                  Icons.comment_outlined,
                  color: Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text('${post['comments']}'),
                const Spacer(),
                const Icon(
                  Icons.share_outlined,
                  color: Colors.grey,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Explore CIVORA',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: civoraNavy,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Discover ideas, discussions, and public knowledge.'),
        const SizedBox(height: 20),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search CIVORA...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Explore Topics',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),
        const TopicTile(
          icon: Icons.account_balance,
          title: 'Politics & Governance',
        ),
        const TopicTile(
          icon: Icons.school,
          title: 'Education & Knowledge',
        ),
        const TopicTile(
          icon: Icons.people,
          title: 'Community Development',
        ),
        const TopicTile(
          icon: Icons.lightbulb_outline,
          title: 'Ideas & Innovation',
        ),
        const TopicTile(
          icon: Icons.public,
          title: 'Society & Culture',
        ),
      ],
    );
  }
}

class TopicTile extends StatelessWidget {
  final IconData icon;
  final String title;

  const TopicTile({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: civoraBlue),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }
}

class CreateScreen extends StatefulWidget {
  final Function(String) onPost;

  const CreateScreen({super.key, required this.onPost});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create a Discussion',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: civoraNavy,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: controller,
            maxLines: 7,
            decoration: InputDecoration(
              hintText: 'Share an idea with the CIVORA community...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final text = controller.text.trim();

                if (text.isNotEmpty) {
                  widget.onPost(text);
                  controller.clear();
                }
              },
              icon: const Icon(Icons.send),
              label: const Text('Publish Discussion'),
              style: ElevatedButton.styleFrom(
                backgroundColor: civoraBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CommunitiesScreen extends StatelessWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Communities',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: civoraNavy,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Connect with people who share your interests.'),
        const SizedBox(height: 20),
        const CommunityTile(
          icon: Icons.account_balance,
          name: 'Governance & Public Affairs',
          members: 'Public discussions on governance',
        ),
        const CommunityTile(
          icon: Icons.school,
          name: 'Education Forum',
          members: 'Ideas about education and learning',
        ),
        const CommunityTile(
          icon: Icons.people,
          name: 'Community Builders',
          members: 'Local issues and solutions',
        ),
        const CommunityTile(
          icon: Icons.lightbulb,
          name: 'Innovation Hub',
          members: 'New ideas and creative thinking',
        ),
      ],
    );
  }
}

class CommunityTile extends StatelessWidget {
  final IconData icon;
  final String name;
  final String members;

  const CommunityTile({
    super.key,
    required this.icon,
    required this.name,
    required this.members,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE8EEFF),
          child: Icon(icon, color: civoraBlue),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(members),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 45,
          backgroundColor: civoraNavy,
          child: Icon(
            Icons.person,
            color: Colors.white,
            size: 50,
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Your Profile',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: civoraNavy,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            'Share ideas. Build influence.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 28),
        const ProfileOption(
          icon: Icons.edit,
          title: 'Edit Profile',
        ),
        const ProfileOption(
          icon: Icons.article_outlined,
          title: 'My Discussions',
        ),
        const ProfileOption(
          icon: Icons.bookmark_outline,
          title: 'Saved Posts',
        ),
        const ProfileOption(
          icon: Icons.settings_outlined,
          title: 'Settings',
        ),
        const ProfileOption(
          icon: Icons.help_outline,
          title: 'Help & Support',
        ),
      ],
    );
  }
}

class ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;

  const ProfileOption({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: civoraBlue),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }
}
