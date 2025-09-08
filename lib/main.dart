import 'package:flutter/material.dart';
import 'package:mtw/screens/admin/data/message_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../screens/membership_screen.dart';
import '../screens/connection_test_screen.dart';
import '../widgets/app_drawer.dart';
import '../providers/theme_provider.dart';
import '../screens/admin/data/members_screen.dart';
import '../screens/admin/data/complaints_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize admin panel connection
  final adminConnection = AdminPanelConnection();
  await adminConnection.initializeConnection();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => adminConnection),
      ],
      child: UnionApp(),
    ),
  );
}

class AdminPanelConnection extends ChangeNotifier {
  bool _isConnected = false;
  bool _isLoading = true;
  String? _errorMessage;

  bool get isConnected => _isConnected;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> initializeConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('https://www.touchcore.co.za/api/health'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      _isConnected = response.statusCode == 200;
      _errorMessage = null;
    } catch (e) {
      _isConnected = false;
      _errorMessage = 'Failed to connect to admin panel: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retryConnection() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await initializeConnection();
  }
}

class UnionApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Labour Union App',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: Color(0xFFEA7E48),
            scaffoldBackgroundColor: Colors.white,
            textTheme: TextTheme(bodyMedium: TextStyle(color: Colors.black87)),
            appBarTheme: AppBarTheme(
              backgroundColor: Color(0xFFEA7E48),
              foregroundColor: Colors.white,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: Color(0xFFEA7E48),
            scaffoldBackgroundColor: Colors.grey[900],
            textTheme: TextTheme(bodyMedium: TextStyle(color: Colors.white)),
            appBarTheme: AppBarTheme(
              backgroundColor: Color(0xFFEA7E48),
              foregroundColor: Colors.white,
            ),
          ),
          home: HomeScreen(),
        );
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  final List<Map<String, dynamic>> features = [
    {'icon': Icons.person_outline, 'label': 'Membership'},
    {'icon': Icons.message_outlined, 'label': 'Messages'},
    {'icon': Icons.event_outlined, 'label': 'Events'},
    {'icon': Icons.emoji_events_outlined, 'label': 'Achievements'},
    {'icon': Icons.insert_drive_file_outlined, 'label': 'Documents'},
    {'icon': Icons.report_problem_outlined, 'label': 'Complaints'},
    {'icon': Icons.photo_library_outlined, 'label': 'Gallery'},
    {'icon': Icons.menu_book_outlined, 'label': 'Training'},
    {'icon': Icons.info_outline, 'label': 'About Us'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      drawer: AppDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with responsive height
                Container(
                  height: MediaQuery.of(context).size.height * 0.25,
                  color: primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Stack(
                    children: [
                      // Hamburger menu at top-left
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Builder(
                          builder:
                              (context) => IconButton(
                                icon: Icon(Icons.menu, color: Colors.white, size: 30),
                                onPressed: () {
                                  Scaffold.of(context).openDrawer();
                                },
                              ),
                        ),
                      ),
                      // Centered logo and app name
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/logo.png',
                              width: 60,
                              height: 60,
                              errorBuilder: (context, error, stackTrace) => Icon(
                                Icons.work,
                                color: Colors.white,
                                size: 60,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Membership App',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search features...',
                              hintStyle: TextStyle(
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Grid Menu with responsive layout
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth > 600 ? 4 : 3;
                      final itemSize = (constraints.maxWidth - (crossAxisCount - 1) * 20) / crossAxisCount;
                      
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: features.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.9,
                        ),
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                              color: isDark ? Theme.of(context).cardColor : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: isDark
                                  ? []
                                  : [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        offset: Offset(2, 2),
                                      ),
                                    ],
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                final label = features[index]['label'];
                                switch (label) {
                                  case 'Membership':
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => MembershipScreen(),
                                      ),
                                    );
                                    break;
                                  case 'Messages':
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => MessagesScreen(),
                                      ),
                                    );
                                    break;
                                  case 'Test Connection':
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ConnectionTestScreen(),
                                      ),
                                    );
                                    break;
                                  case 'Members Data':
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const MembersDataScreen(),
                                      ),
                                    );
                                    break;
                                  case 'Complaints Data':
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const ComplaintsDataScreen(),
                                      ),
                                    );
                                    break;
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      features[index]['icon'],
                                      color: primaryColor,
                                      size: 28,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      features[index]['label'],
                                      style: TextStyle(
                                        color: isDark ? Colors.white : Colors.black87,
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
