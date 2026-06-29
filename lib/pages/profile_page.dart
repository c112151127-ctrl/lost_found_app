import 'package:flutter/material.dart';

import '../models/item.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/item_card.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> logout() async {
    await AuthService().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的發布'),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text('尚未登入'))
          : StreamBuilder<List<LostItem>>(
              stream: FirestoreService().getMyItems(user.uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('讀取失敗：${snapshot.error}'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final items = snapshot.data!;

                return ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.indigo.withValues(alpha: 0.12),
                      child: const Icon(
                        Icons.person,
                        size: 42,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        user.email ?? '使用者',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      '我的發布紀錄',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 60),
                        child: Center(
                          child: Text(
                            '你目前還沒有發布任何資料',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ...items.map((item) => ItemCard(item: item)),
                  ],
                );
              },
            ),
    );
  }
}