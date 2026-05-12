import 'package:flutter/material.dart';
import '../state/database_helper.dart';

class PengaturanPage extends StatefulWidget {
  @override
  _PengaturanPageState createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();

  void _gantiPassword() async {
    final db = DatabaseHelper.instance;
    final user = await db.getUser('user');
    if (user == null || _oldPassController.text != user['password']) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Password lama salah')));
      return;
    }
    await db.updatePassword('user', _newPassController.text);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Password berhasil diganti')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pengaturan')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _oldPassController,
              obscureText: true,
              decoration: InputDecoration(labelText: 'Password Saat Ini'),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _newPassController,
              obscureText: true,
              decoration: InputDecoration(labelText: 'Password Baru'),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _gantiPassword,
              child: Text('Ganti Password'),
            ),
            SizedBox(height: 32),
            Divider(height: 1),
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/foto.png'),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Nama: Krisna Andika Wijaya',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('NIM: 2241720118'),
                  Text(
                    'DEVELOPER APLIKASI',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
