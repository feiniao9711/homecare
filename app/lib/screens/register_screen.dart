import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:homecare/providers/auth_provider.dart';
import 'package:homecare/services/background_task.dart';
import 'package:homecare/screens/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String phone;
  const RegisterScreen({super.key, required this.phone});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _register() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请设置您的唯一标识')),
      );
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(widget.phone, name);
    if (!mounted) return;
    if (ok) {
      startBackgroundLocation();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? '注册失败')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置唯一标识')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('首次登录，请设置您的唯一标识', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text('手机号: ${widget.phone}', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 32),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: '唯一标识（可以是中文姓名）',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                  helperText: '设置后将无法修改',
                ),
                maxLength: 50,
              ),
              const SizedBox(height: 24),
              Consumer<AuthProvider>(
                builder: (_, auth, __) => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.loading ? null : _register,
                    child: auth.loading
                        ? const SizedBox(height: 20, width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('确认设置'),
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
