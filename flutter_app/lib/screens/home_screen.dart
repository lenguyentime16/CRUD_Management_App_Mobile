import 'package:flutter/material.dart';
import 'package:crud_mobile/models/user.dart';
import 'package:crud_mobile/services/api_service.dart';
import 'package:crud_mobile/services/secure_storage_service.dart';
import 'package:crud_mobile/utils/helpers.dart';
import 'package:crud_mobile/screens/products_list_screen.dart';
import 'package:crud_mobile/screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<User>> _usersFuture;
  User? _currentUser;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final email = await SecureStorageService.getEmail();
    if (email != null) {
      final users = await ApiService.getUsers();
      if (users['success'] && mounted) {
        final userList = users['data'] as List<User>;
        final currentUser = userList.firstWhere(
          (u) => u.email == email,
          orElse: () => userList.isNotEmpty
              ? userList[0]
              : User(
                  id: '',
                  username: 'User',
                  email: email,
                  image: null,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
        );
        setState(() {
          _currentUser = currentUser;
        });
      }
    }
  }

  void _loadUsers() {
    setState(() {
      _usersFuture = _fetchUsers();
    });
  }

  Future<List<User>> _fetchUsers() async {
    final result = await ApiService.getUsers();
    if (result['success']) {
      return result['data'];
    } else {
      throw Exception(result['error']);
    }
  }

  Future<void> _deleteUser(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: const Text('Are you sure you want to delete this user?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      LoadingDialog.show(context, 'Deleting...');
      final result = await ApiService.deleteUser(id);
      if (mounted) {
        LoadingDialog.hide(context);
        if (result['success']) {
          SnackBarHelper.showSuccess(context, 'User deleted');
          _loadUsers();
        } else {
          SnackBarHelper.showError(context, result['error']);
        }
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await SecureStorageService.clearAll();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _selectedTab == 0
            ? const Text('Users')
            : _selectedTab == 1
                ? const Text('Products')
                : const Text('Settings'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade700, Colors.purple.shade400],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _currentUser?.image != null && _currentUser!.image!.isNotEmpty
                      ? CircleAvatar(
                          radius: 32,
                          backgroundImage: NetworkImage(
                            'http://localhost:3000${_currentUser!.image}',
                          ),
                          onBackgroundImageError: (_, __) {
                            // Handle error
                          },
                        )
                      : CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person,
                              size: 32, color: Colors.purple.shade700),
                        ),
                  const SizedBox(height: 12),
                  Text(
                    _currentUser?.username ?? 'User',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _currentUser?.email ?? 'user@example.com',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Users'),
              selected: _selectedTab == 0,
              onTap: () {
                setState(() => _selectedTab = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text('Products'),
              selected: _selectedTab == 1,
              onTap: () {
                setState(() => _selectedTab = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              selected: _selectedTab == 2,
              onTap: () {
                setState(() => _selectedTab = 2);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: _selectedTab == 0
          ? _buildUsersTab()
          : _selectedTab == 1
              ? _buildProductsTab()
              : _buildSettingsTab(),
      floatingActionButton: _selectedTab == 0
          ? FloatingActionButton(
              heroTag: null,
              onPressed: () => Navigator.pushNamed(context, '/add-edit-user'),
              child: const Icon(Icons.add),
            )
          : _selectedTab == 1
              ? FloatingActionButton(
                  heroTag: null,
                  onPressed: () =>
                      Navigator.pushNamed(context, '/add-edit-product'),
                  child: const Icon(Icons.add),
                )
              : null,
    );
  }

  Widget _buildUsersTab() {
    return RefreshIndicator(
      onRefresh: () async => _loadUsers(),
      child: FutureBuilder<List<User>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadUsers,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text('No users yet'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: user.image != null && user.image!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            'http://localhost:3000${user.image}',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.person),
                            ),
                          ),
                        )
                      : Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.person),
                        ),
                  title: Text(user.username),
                  subtitle: Text(user.email),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('View'),
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/user-detail',
                          arguments: user.id,
                        ),
                      ),
                      PopupMenuItem(
                        child: const Text('Edit'),
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/add-edit-user',
                          arguments: user.id,
                        ),
                      ),
                      PopupMenuItem(
                        child: const Text('Delete',
                            style: TextStyle(color: Colors.red)),
                        onTap: () => _deleteUser(user.id),
                      ),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/user-detail',
                    arguments: user.id,
                  ),
                ),
              );
            },
          );
        },
      ),
      // This should have a floatingActionButton added to parent Scaffold
    );
  }

  Widget _buildProductsTab() {
    return const ProductsListScreen();
  }

  Widget _buildSettingsTab() {
    if (_currentUser == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    return SettingsScreen(user: _currentUser!);
  }
}
