import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:homecare/providers/group_provider.dart';
import 'package:homecare/screens/member_detail_screen.dart';
import 'package:homecare/config/theme.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupDetailScreen({super.key, required this.groupId, required this.groupName});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupProvider>().loadMembers(widget.groupId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.groupName),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<GroupProvider>().loadMembers(widget.groupId),
          ),
        ],
      ),
      body: Consumer<GroupProvider>(
        builder: (_, gp, __) {
          if (gp.loading && gp.members.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (gp.members.isEmpty) {
            return const Center(child: Text('暂无成员'));
          }
          return RefreshIndicator(
            onRefresh: () => gp.loadMembers(widget.groupId),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: gp.members.length,
              itemBuilder: (_, i) {
                final m = gp.members[i];
                final hasLocation = m.latitude != null && m.longitude != null;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: hasLocation ? AppTheme.success : Colors.grey,
                      child: Text(m.uniqueName.isNotEmpty ? m.uniqueName[0] : '?',
                          style: const TextStyle(color: Colors.white)),
                    ),
                    title: Text(m.uniqueName, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.phone, style: const TextStyle(fontSize: 12)),
                        if (m.lastLocationAt != null)
                          Text('最后更新: ${m.lastLocationAt}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        if (!hasLocation)
                          const Text('暂无位置', style: TextStyle(fontSize: 11, color: Colors.orange)),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    isThreeLine: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MemberDetailScreen(
                            userId: m.id,
                            userName: m.uniqueName,
                            phone: m.phone,
                          ),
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
    );
  }
}
