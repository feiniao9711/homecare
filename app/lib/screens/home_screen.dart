import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:homecare/providers/auth_provider.dart';
import 'package:homecare/providers/group_provider.dart';
import 'package:homecare/services/location_service.dart';
import 'package:homecare/screens/login_screen.dart';
import 'package:homecare/screens/join_group_screen.dart';
import 'package:homecare/config/theme.dart';
import 'package:homecare/screens/group_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final LocationService? locationService;
  const HomeScreen({super.key, this.locationService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.locationService?.startBackgroundUpload();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupProvider>().loadMyGroups();
    });
  }

  void _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('homecare'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout, tooltip: '退出'),
        ],
      ),
      body: Consumer<GroupProvider>(
        builder: (_, gp, __) {
          if (gp.loading && gp.groups.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (gp.error != null && gp.groups.isEmpty) {
            return Center(child: Text('加载失败: ${gp.error}'));
          }
          if (gp.groups.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('暂无群组，点击右下角加入', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => gp.loadMyGroups(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: gp.groups.length,
              itemBuilder: (_, i) {
                final g = gp.groups[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primary,
                      child: Text(g.name[0], style: const TextStyle(color: Colors.white)),
                    ),
                    title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text('ID: ${g.id}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GroupDetailScreen(groupId: g.id, groupName: g.name),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const JoinGroupScreen()),
          );
        },
        icon: const Icon(Icons.group_add),
        label: const Text('加入群组'),
      ),
    );
  }
}
