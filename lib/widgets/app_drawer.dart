import 'package:flutter/material.dart';
import 'package:mtw/screens/admin/auth/admin_login_screen.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header with user info
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
            accountName: Text(
              'Guest User',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: Text(
              'Login or Register',
              style: TextStyle(fontSize: 14),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                color: Theme.of(context).primaryColor,
                size: 40,
              ),
            ),
          ),

          // Login/Register section
          ListTile(
            leading: Icon(Icons.login),
            title: Text('Login'),
            onTap: () {
              // Navigate to login screen
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.person_add),
            title: Text('Register'),
            onTap: () {
              // Show version info dialog
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: Text('App Version'),
                      content: Text(
                        'Labour Union App v1.0.0\n\nBuilt with Flutter',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('OK'),
                        ),
                      ],
                    ),
              );
            },
          ),

          Divider(),

          // Dark mode switch
          ListTile(
            leading: Icon(
              themeProvider.themeMode == ThemeMode.dark
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            title: Text('Dark Mode'),
            trailing: Switch(
              value: themeProvider.themeMode == ThemeMode.dark,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),
            onTap: () {
              themeProvider.toggleTheme(
                themeProvider.themeMode != ThemeMode.dark,
              );
            },
          ),

          Divider(),

          // Version number
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            subtitle: Text('1.0.0'),
            onTap: () {
              // Show version info dialog
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: Text('App Version'),
                      content: Text(
                        'Labour Union App v1.0.0\n\nBuilt with Flutter',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('OK'),
                        ),
                      ],
                    ),
              );
            },
          ),

          // About section
          ListTile(
            leading: Icon(Icons.help_outline),
            title: Text('About'),
            onTap: () {
              // Show about dialog
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: Text('About'),
                      content: Text(
                        'Labour Union Membership App\n\nManage your union membership, track complaints, and stay connected.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('OK'),
                        ),
                      ],
                    ),
              );
            },
          ),
        ],
      ),
    );
  }
}
