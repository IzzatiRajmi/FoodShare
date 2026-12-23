import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';
import '../login_screen.dart';
import 'admin_overview_page.dart';
import 'admin_posts_page.dart';
import 'admin_reports_page.dart';

class AdminShell extends StatefulWidget{
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell>{
  int _index=0; // 0 = Overview 1=All Post 2= Report
  final AuthService _authService = AuthService();

  static const List<String> _titles = ['Overview','All Posts', 'Reports'];

  void _goTo(int newIndex){
    setState((){
      _index = newIndex;
    });
  }

  Future<void> _logout() async {
    await _authService.logout();
    if(mounted){
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context)=> const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context){
    final pages = [
      AdminOverviewPage(onOpenReports: () => _goTo(2)),
      const AdminPostsPage(),
      const AdminReportsPage(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(_titles[_index]),
        backgroundColor:Colors.white,
        foregroundColor:  Colors.black,
        elevation: 0,
      ),
      drawer: _buildDrawer(),
      body: pages[_index],
    );
  }

  Widget _buildDrawer(){
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            decoration: BoxDecoration(color: Colors.green[50]),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.green[100],
                    child: Icon(Icons.admin_panel_settings, size: 28, color: Colors.green[800]),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'FoodShare Admin',
                    style: TextStyle(fontSize:18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    email,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
          ),
          _menuItem(Icons.dashboard_outlined,'Overview',0),
          _menuItem(Icons.restaurant_menu, 'All Posts', 1),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
            .collection('reports')
            .where('status', isEqualTo: 'pending')
            .snapshots(),
          builder: (context, snapshot){
            final pending = snapshot.data?.docs.length ?? 0;
            return _menuItem(
              Icons.flag_outlined,
              'Reports',
              2,
              trailing: pending > 0 
                ? Container (
                  padding: 
                  EdgeInsets.symmetric(horizontal: 8,vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$pending',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                :null,
            );
          },
          ),
          Spacer(),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color:Colors.red[400]),
            title: Text('Log out'),
            onTap: _logout,
          ),
          SizedBox(height:12),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, int index,{Widget? trailing}){
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(label),
      selected: _index == index,
      selectedColor: Colors.green[800],
      selectedTileColor: Colors.green[50],
      onTap: (){
        Navigator.pop(context); //close the drawer first
        _goTo(index);
      },
    );
  }
}