import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:homecare/providers/group_provider.dart';

class JoinGroupScreen extends StatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  final _nameCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  void _join() async {
    final name = _nameCtrl.text.trim();
    final pwd = _pwdCtrl.text.trim();
    if (name.isEmpty || pwd.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入群组名称和密码')),
      );
      return;
    }
    final gp = context.read<GroupProvider>();
    final ok = await gp.joinGroup(name, pwd);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('加入群组成功')),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(gp.error ?? '加入失败')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('加入群组')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('输入群组信息加入', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: '群组名称',
                  prefixIcon: Icon(Icons.group),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pwdCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '群组密码',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              const Text('连续3次密码错误将被列入黑名单',
                  style: TextStyle(color: Colors.red, fontSize: 12)),
              const SizedBox(height: 24),
              Consumer<GroupProvider>(
                builder: (_, gp, __) => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: gp.loading ? null : _join,
                    child: gp.loading
                        ? const SizedBox(height: 20, width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('确认加入'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
