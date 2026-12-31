import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://pqqzgtuvesgaqhhirwry.supabase.co';
const supabasePublishableKey = 'sb_publishable_bejARWDYnmpk8jIwCEUDog_MDhP6cKi';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabasePublishableKey);
  runApp(const PlixWaveApp());
}
final supa = Supabase.instance.client;

class PlixWaveApp extends StatelessWidget {
  const PlixWaveApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'PLIXWAVE', debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff2563eb), brightness: Brightness.light),
      scaffoldBackgroundColor: const Color(0xfff5f7fb),
      textTheme: GoogleFonts.manropeTextTheme(),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xff111827), foregroundColor: Colors.white),
      useMaterial3: true,
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: supa.auth.onAuthStateChange,
    builder: (_, snap) {
      if (supa.auth.currentSession == null) return const AuthScreen();
      return const Shell();
    },
  );
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override State<AuthScreen> createState() => _AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  final email=TextEditingController(), password=TextEditingController(), username=TextEditingController();
  bool signup=false, busy=false, showPassword=false;
  String error='';
  Future<void> submit() async {
    setState(() {busy=true; error='';});
    try {
      if (signup) {
        final res = await supa.auth.signUp(
          email: email.text.trim(),
          password: password.text,
        );
        // With email confirmation enabled, Supabase returns no session yet.
        // Do not write to profiles until the user is authenticated.
        if (res.session != null && res.user != null) {
          final chosenUsername = username.text.trim().isEmpty
              ? email.text.trim().split('@').first
              : username.text.trim();
          await supa.from('profiles').upsert({
            'id': res.user!.id,
            'username': chosenUsername,
            'full_name': '',
          });
        }
        if (mounted && res.session == null) {
          setState(() => error =
              'Account created. Check your email to verify, then sign in.');
        }
      } else {
        final auth = await supa.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
        // Create a profile after sign-in if the signup trigger did not create it.
        final user = auth.user;
        if (user != null) {
          final existing = await supa
              .from('profiles')
              .select('id')
              .eq('id', user.id)
              .maybeSingle();
          if (existing == null) {
            final chosenUsername = username.text.trim().isEmpty
                ? email.text.trim().split('@').first
                : username.text.trim();
            await supa.from('profiles').insert({
              'id': user.id,
              'username': chosenUsername,
              'full_name': '',
            });
          }
        }
      }
    } on AuthException catch(e) { if(mounted) setState(()=>error=e.message); }
      catch(e) { if(mounted) setState(()=>error=e.toString()); }
    finally {if(mounted)setState(()=>busy=false);}
  }
  Future<void> forgot() async {
    final controller=TextEditingController(text:email.text.trim());
    final chosen=await showDialog<String>(context:context,builder:(_)=>AlertDialog(
      title:const Text('Reset password'),content:TextField(controller:controller,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Email address')),
      actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(context,controller.text.trim()),child:const Text('Send link'))]));
    if(chosen==null||chosen.isEmpty)return;
    try {await supa.auth.resetPasswordForEmail(chosen); if(mounted)msg(context,'Password reset email requested. Check your inbox and spam folder.');}
    catch(e){if(mounted)msg(context,'Could not send reset link: $e');}
  }
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const SizedBox(height:24),const Icon(Icons.waves_rounded,size:68,color:Color(0xff2563eb)),const SizedBox(height:8),
    Text('PLIXWAVE',textAlign:TextAlign.center,style:GoogleFonts.manrope(fontSize:30,fontWeight:FontWeight.w900,letterSpacing:1.5)),const Text('Come for the fun. Leave with something valuable.',textAlign:TextAlign.center),
    const SizedBox(height:32),Text(signup?'Create your account':'Welcome back',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),
    if(signup) TextField(controller:username,decoration:const InputDecoration(labelText:'Username',prefixIcon:Icon(Icons.alternate_email))),
    TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Email',prefixIcon:Icon(Icons.email_outlined))),
    TextField(controller:password,obscureText:!showPassword,decoration:InputDecoration(labelText:'Password',prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(onPressed:()=>setState(()=>showPassword=!showPassword),icon:Icon(showPassword?Icons.visibility_off:Icons.visibility)))),
    if(error.isNotEmpty) Padding(padding:const EdgeInsets.only(top:12),child:Text(error,style:const TextStyle(color:Colors.red))),
    const SizedBox(height:16),FilledButton(onPressed:busy?null:submit,child:Text(busy?'Please wait…':signup?'Create account':'Sign in')),
    if(!signup)TextButton(onPressed:forgot,child:const Text('Forgot password?')),
    TextButton(onPressed:()=>setState(()=>signup=!signup),child:Text(signup?'Already have an account? Sign in':'New to PLIXWAVE? Create account')),
  ]))))));
}

class Shell extends StatefulWidget { const Shell({super.key}); @override State<Shell> createState()=>_ShellState(); }
class _ShellState extends State<Shell>{
  int index=0;
  final pages=const [HomeScreen(),DiscoverScreen(),CreateScreen(),CommunitiesScreen(),ProfileScreen()];
  final labels=['Home','Discover','Create','Communities','Profile'];
  final icons=[Icons.home_rounded,Icons.explore_rounded,Icons.add_box_rounded,Icons.groups_rounded,Icons.person_rounded];
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('PLIXWAVE',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1)),actions:[
      IconButton(tooltip:'Notifications',icon:const Icon(Icons.notifications_none),onPressed:()=>openPage(context,const NotificationsScreen())),
      IconButton(tooltip:'Messages',icon:const Icon(Icons.chat_bubble_outline),onPressed:()=>openPage(context,const MessagesScreen())),
      IconButton(tooltip:'Settings',icon:const Icon(Icons.settings_outlined),onPressed:()=>openPage(context,const SettingsScreen())),
    ]),
    body:IndexedStack(index:index,children:pages),
    bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(v)=>setState(()=>index=v),destinations:List.generate(5,(i)=>NavigationDestination(icon:Icon(icons[i]),label:labels[i]))),
  );
}

void openPage(BuildContext context,Widget page)=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>page));
void msg(BuildContext c,String s)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(s)));
Widget sectionTitle(String title,{String? subtitle})=>Padding(padding:const EdgeInsets.fromLTRB(16,18,16,10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800)),if(subtitle!=null)Text(subtitle,style:const TextStyle(color:Colors.black54))]));
Widget waitOrError(AsyncSnapshot snap)=>snap.hasError?Center(child:Padding(padding:const EdgeInsets.all(20),child:Text('Could not load content. ${snap.error}'))):const Center(child:CircularProgressIndicator());

class HomeScreen extends StatefulWidget{const HomeScreen({super.key});@override State<HomeScreen> createState()=>_HomeScreenState();}
class _HomeScreenState extends State<HomeScreen>{
 bool grow=false;
 Future<List<Map<String,dynamic>>> load()=>supa.from('posts').select('id,author_id,community_id,content,post_type,created_at').order('created_at',ascending:false).limit(50);
 @override Widget build(BuildContext context)=>Column(children:[
  Padding(padding:const EdgeInsets.all(12),child:SegmentedButton<bool>(segments:const [ButtonSegment(value:false,label:Text('VIBE'),icon:Icon(Icons.play_circle_outline)),ButtonSegment(value:true,label:Text('GROW'),icon:Icon(Icons.lightbulb_outline))],selected:{grow},onSelectionChanged:(v)=>setState(()=>grow=v.first))),
  Expanded(child:FutureBuilder<List<Map<String,dynamic>>>(future:load(),builder:(c,s){if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(s.hasError)return waitOrError(s);final rows=s.data??[];if(rows.isEmpty)return const EmptyFeed();return RefreshIndicator(onRefresh:()async=>setState((){}),child:ListView.builder(itemCount:rows.length,itemBuilder:(c,i)=>PostCard(post:rows[i])));})),
 ]);
}
class EmptyFeed extends StatelessWidget{const EmptyFeed({super.key});@override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.waves,size:56,color:Color(0xff2563eb)),const Text('Your feed starts here',style:TextStyle(fontWeight:FontWeight.bold,fontSize:20)),const Text('Create a post or explore communities to connect.') ,FilledButton(onPressed:()=>openPage(context,const DiscoverScreen()),child:const Text('Explore'))])));}
class PostCard extends StatelessWidget{final Map<String,dynamic> post;const PostCard({super.key,required this.post});@override Widget build(BuildContext context)=>Card(margin:const EdgeInsets.fromLTRB(12,5,12,10),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Row(children:[const CircleAvatar(child:Icon(Icons.person)),const SizedBox(width:10),Expanded(child:Text('PLIXWAVE member',style:const TextStyle(fontWeight:FontWeight.bold))),Text((post['post_type']??'discussion').toString())]),
 const SizedBox(height:12),Text((post['content']??'').toString(),style:const TextStyle(fontSize:16)),
 const Divider(),Wrap(spacing:8,children:[TextButton.icon(onPressed:()=>msg(context,'Reactions will be connected in the next backend stage.'),icon:const Icon(Icons.favorite_border),label:const Text('Like')),TextButton.icon(onPressed:()=>openPage(context,CommentsScreen(postId:post['id'].toString())),icon:const Icon(Icons.mode_comment_outlined),label:const Text('Comment')),TextButton.icon(onPressed:()=>msg(context,'Post link sharing is coming soon.'),icon:const Icon(Icons.share_outlined),label:const Text('Share'))])
 ])));}
class CreateScreen extends StatefulWidget{const CreateScreen({super.key});@override State<CreateScreen> createState()=>_CreateScreenState();}
class _CreateScreenState extends State<CreateScreen>{final text=TextEditingController();bool busy=false;String type='discussion';
 Future<void> publish()async{if(text.text.trim().isEmpty){msg(context,'Write something first.');return;}setState(()=>busy=true);try{await supa.from('posts').insert({'author_id':supa.auth.currentUser!.id,'content':text.text.trim(),'post_type':type});text.clear();if(mounted)msg(context,'Your post was published!');}catch(e){if(mounted)msg(context,'Publishing failed: $e');}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[sectionTitle('Create a post',subtitle:'Share something with the PLIXWAVE community.'),DropdownButtonFormField<String>(value:type,items:const [DropdownMenuItem(value:'discussion',child:Text('Discussion')),DropdownMenuItem(value:'article',child:Text('Article')),DropdownMenuItem(value:'poll',child:Text('Poll')),DropdownMenuItem(value:'civic_report',child:Text('Civic report'))],onChanged:(v)=>setState(()=>type=v!),decoration:const InputDecoration(labelText:'Post type')),const SizedBox(height:12),TextField(controller:text,minLines:6,maxLines:12,decoration:const InputDecoration(hintText:'What would you like to share?',border:OutlineInputBorder())),const SizedBox(height:12),FilledButton.icon(onPressed:busy?null:publish,icon:const Icon(Icons.send),label:Text(busy?'Publishing…':'Publish'))]);}

class DiscoverScreen extends StatelessWidget{const DiscoverScreen({super.key});
 static const cats=[('Technology','Innovation, digital life and ideas',Icons.memory),('Education','Skills, learning and study',Icons.school),('Business','Entrepreneurship and opportunities',Icons.business_center),('World','Global affairs and culture',Icons.public),('Science','Research and discoveries',Icons.science),('Creativity','Art, design and expression',Icons.palette)];
 @override Widget build(BuildContext context)=>ListView(children:[sectionTitle('Explore the world',subtitle:'Choose a topic to open its dedicated feed.'),Padding(padding:const EdgeInsets.all(12),child:GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:1.15,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:cats.length,itemBuilder:(c,i){final x=cats[i];return InkWell(borderRadius:BorderRadius.circular(18),onTap:()=>openPage(context,TopicScreen(topic:x.$1,description:x.$2,icon:x.$3)),child:Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(x.$3,size:40,color:const Color(0xff2563eb)),const SizedBox(height:10),Text(x.$1,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text(x.$2,textAlign:TextAlign.center,style:const TextStyle(fontSize:12,color:Colors.black54))]))));}))]);}
class TopicScreen extends StatefulWidget{final String topic,description;final IconData icon;const TopicScreen({super.key,required this.topic,required this.description,required this.icon});@override State<TopicScreen> createState()=>_TopicScreenState();}
class _TopicScreenState extends State<TopicScreen>{Future<List<Map<String,dynamic>>> load()=>supa.from('posts').select('id,author_id,content,post_type,created_at').order('created_at',ascending:false).limit(50);@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.topic)),body:Column(children:[Container(width:double.infinity,padding:const EdgeInsets.all(18),child:Row(children:[Icon(widget.icon,size:36),const SizedBox(width:12),Expanded(child:Text(widget.description))])),Expanded(child:FutureBuilder<List<Map<String,dynamic>>>(future:load(),builder:(c,s){if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(s.hasError)return waitOrError(s);final rows=s.data??[];return rows.isEmpty?Center(child:Text('No ${widget.topic} posts yet. Be the first to share.')):ListView(children:rows.map((p)=>PostCard(post:p)).toList());}))]));}

class CommunitiesScreen extends StatelessWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: supa
            .from('communities')
            .select('id,name,description,created_at')
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return waitOrError(snapshot);

          final communities = snapshot.data ?? [];
          return ListView(
            children: [
              sectionTitle(
                'Communities',
                subtitle: 'Find people around shared interests.',
              ),
              if (communities.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No communities yet. Community creation will be enabled after the schema setup.',
                  ),
                ),
              ...communities.map(
                (community) => ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.groups),
                  ),
                  title: Text(community['name']?.toString() ?? 'Community'),
                  subtitle: Text(
                    community['description']?.toString() ?? '',
                  ),
                  onTap: () => openPage(
                    context,
                    DetailScreen(
                      title: community['name']?.toString() ?? 'Community',
                      description:
                          community['description']?.toString() ??
                          'Community space',
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget{const ProfileScreen({super.key});@override Widget build(BuildContext context){final user=supa.auth.currentUser;return ListView(children:[sectionTitle('Your profile'),const SizedBox(height:8),const Center(child:CircleAvatar(radius:44,child:Icon(Icons.person,size:44))),Center(child:Text(user?.email??'Member',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold))),const SizedBox(height:16),ListTile(leading:const Icon(Icons.edit),title:const Text('Edit profile'),onTap:()=>openPage(context,const EditProfileScreen())),ListTile(leading:const Icon(Icons.bookmark_border),title:const Text('Knowledge Vault'),onTap:()=>openPage(context,const VaultScreen())),ListTile(leading:const Icon(Icons.settings),title:const Text('Settings & security'),onTap:()=>openPage(context,const SettingsScreen()))]);}}
class EditProfileScreen extends StatefulWidget{const EditProfileScreen({super.key});@override State<EditProfileScreen> createState()=>_EditProfileScreenState();}
class _EditProfileScreenState extends State<EditProfileScreen>{final username=TextEditingController(),full=TextEditingController(),bio=TextEditingController();bool loading=true;@override void initState(){super.initState();load();}Future<void> load()async{try{final p=await supa.from('profiles').select('username,full_name,bio').eq('id',supa.auth.currentUser!.id).maybeSingle();if(p!=null){username.text=p['username']??'';full.text=p['full_name']??'';bio.text=p['bio']??'';}}catch(_){}if(mounted)setState(()=>loading=false);}Future<void> save()async{try{await supa.from('profiles').upsert({'id':supa.auth.currentUser!.id,'username':username.text.trim(),'full_name':full.text.trim(),'bio':bio.text.trim()});if(mounted){msg(context,'Profile saved.');Navigator.pop(context);}}catch(e){if(mounted)msg(context,'Save failed: $e');}}@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Edit profile')),body:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[TextField(controller:username,decoration:const InputDecoration(labelText:'Username')),TextField(controller:full,decoration:const InputDecoration(labelText:'Full name')),TextField(controller:bio,minLines:3,maxLines:5,decoration:const InputDecoration(labelText:'Bio')),const SizedBox(height:16),FilledButton(onPressed:save,child:const Text('Save profile'))]));}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = supa.auth.currentUser?.email ?? 'No email available';

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          sectionTitle('Account & preferences'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Account'),
            subtitle: Text(email),
            onTap: () => openPage(
              context,
              DetailScreen(
                title: 'Account',
                description: 'Your signed-in email: $email',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Security'),
            subtitle: const Text('Password reset and account protection'),
            onTap: () => openPage(context, const SecurityScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            onTap: () => openPage(context, const NotificationsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy'),
            onTap: () => openPage(
              context,
              const DetailScreen(
                title: 'Privacy',
                description:
                    'Privacy controls are being connected to backend policies.',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            onTap: () => openPage(
              context,
              const DetailScreen(
                title: 'Language',
                description: 'English is currently selected. Additional languages will be added.',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & support'),
            onTap: () => openPage(
              context,
              const DetailScreen(
                title: 'Help & support',
                description: 'Contact support: support@plixwave.example',
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Sign out',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () async {
              await supa.auth.signOut();
            },
          ),
        ],
      ),
    );
  }
}

class SecurityScreen extends StatelessWidget{const SecurityScreen({super.key});Future<void> reset(BuildContext context)async{try{await supa.auth.resetPasswordForEmail(supa.auth.currentUser!.email!);if(context.mounted)msg(context,'Password reset email sent.');}catch(e){if(context.mounted)msg(context,'Request failed: $e');}}@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Security')),body:ListView(children:[sectionTitle('Security controls'),ListTile(leading:const Icon(Icons.email_outlined),title:const Text('Send password reset email'),subtitle:Text(supa.auth.currentUser?.email??''),onTap:()=>reset(context)),const ListTile(leading:Icon(Icons.verified_user_outlined),title:Text('Protected by Supabase authentication'),subtitle:Text('Database access is governed by Row Level Security policies.'))]));}
class NotificationsScreen extends StatelessWidget{const NotificationsScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Notifications')),body:const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Notifications screen is connected as a destination. Event-driven notification records will be enabled with the notification backend.'))));}
class MessagesScreen extends StatelessWidget{const MessagesScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Messages')),body:const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Messaging destination is ready. Direct conversations and real-time message storage require the messaging SQL stage.'))));}
class VaultScreen extends StatelessWidget{const VaultScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Knowledge Vault')),body:const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Your saved knowledge space. Saving and folder management will be enabled with the vault backend.'))));}
class CommentsScreen extends StatefulWidget{final String postId;const CommentsScreen({super.key,required this.postId});@override State<CommentsScreen> createState()=>_CommentsScreenState();}
class _CommentsScreenState extends State<CommentsScreen>{final text=TextEditingController();Future<List<Map<String,dynamic>>> load()=>supa.from('comments').select('id,author_id,content,created_at').eq('post_id',widget.postId).order('created_at');Future<void> send()async{if(text.text.trim().isEmpty)return;try{await supa.from('comments').insert({'post_id':widget.postId,'author_id':supa.auth.currentUser!.id,'content':text.text.trim()});text.clear();setState((){});}catch(e){msg(context,'Comment failed: $e');}}@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Comments')),body:Column(children:[Expanded(child:FutureBuilder<List<Map<String,dynamic>>>(future:load(),builder:(c,s){if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());if(s.hasError)return waitOrError(s);final a=s.data??[];return a.isEmpty?const Center(child:Text('No comments yet.')):ListView(children:a.map((x)=>ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(x['content']??''),subtitle:const Text('PLIXWAVE member'))).toList());})),SafeArea(child:Padding(padding:const EdgeInsets.all(8),child:Row(children:[Expanded(child:TextField(controller:text,decoration:const InputDecoration(hintText:'Write a comment',border:OutlineInputBorder()))),IconButton(onPressed:send,icon:const Icon(Icons.send))])))]));}
class DetailScreen extends StatelessWidget{final String title,description;const DetailScreen({super.key,required this.title,required this.description});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(title)),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Text(description,textAlign:TextAlign.center,style:const TextStyle(fontSize:17)))));}
