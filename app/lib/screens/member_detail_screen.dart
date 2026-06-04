import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:homecare/providers/location_provider.dart';
import 'package:homecare/config/theme.dart';
import 'package:homecare/screens/map_screen.dart';

class MemberDetailScreen extends StatefulWidget {
  final int userId;
  final String userName;
  final String phone;

  const MemberDetailScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.phone,
  });

  @override
  State<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends State<MemberDetailScreen> {
  @override
  void initState() {
    super.initState();
    final loc = context.read<LocationProvider>();
    loc.loadLatest(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.userName)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 成员信息卡片
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppTheme.primary,
                          child: Text(widget.userName.isNotEmpty ? widget.userName[0] : '?',
                              style: const TextStyle(color: Colors.white, fontSize: 20)),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.userName,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text(widget.phone, style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ]),
                      const Divider(height: 24),
                      Consumer<LocationProvider>(
                        builder: (_, lp, __) {
                          if (lp.latest == null) {
                            return const Text('暂无位置信息', style: TextStyle(color: Colors.grey));
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('经度: ${lp.latest!.longitude.toStringAsFixed(6)}'),
                              const SizedBox(height: 4),
                              Text('纬度: ${lp.latest!.latitude.toStringAsFixed(6)}'),
                              if (lp.latest!.recordedAt != null)
                                Text('更新时间: ${lp.latest!.recordedAt}',
                                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // 操作按钮
              Consumer<LocationProvider>(
                builder: (_, lp, __) {
                  return Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.location_on),
                          label: const Text('查看实时位置'),
                          onPressed: lp.latest != null
                              ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => MapScreen(
                                        title: '${widget.userName} 的位置',
                                        latitude: lp.latest!.latitude,
                                        longitude: lp.latest!.longitude,
                                      ),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.timeline),
                          label: const Text('最近轨迹'),
                          onPressed: lp.latest != null
                              ? () async {
                                  final messenger = ScaffoldMessenger.of(context);
                                  await lp.loadTrack(widget.userId);
                                  if (!mounted) return;
                                  if (lp.track.isEmpty) {
                                    messenger.showSnackBar(
                                      const SnackBar(content: Text('暂无轨迹数据')),
                                    );
                                    return;
                                  }
                                  if (!context.mounted) return;
                                  _showTrackDialog(context, lp);
                                }
                              : null,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTrackDialog(BuildContext context, LocationProvider lp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${widget.userName} 最近轨迹'),
        content: SizedBox(
          width: double.maxFinite,
          height: 200,
          child: ListView.builder(
            itemCount: lp.track.length,
            itemBuilder: (_, i) {
              final pt = lp.track[i];
              return ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 12,
                  backgroundColor: AppTheme.primary,
                  child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                ),
                title: Text('${pt.latitude.toStringAsFixed(6)}, ${pt.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 13)),
                subtitle: Text(pt.recordedAt ?? '', style: const TextStyle(fontSize: 11)),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (lp.track.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MapScreen(
                      title: '${widget.userName} 轨迹',
                      latitude: lp.track.first.latitude,
                      longitude: lp.track.first.longitude,
                    ),
                  ),
                );
              }
            },
            child: const Text('地图查看'),
          ),
        ],
      ),
    );
  }
}
