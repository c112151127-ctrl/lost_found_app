import 'package:flutter/material.dart';

import '../models/item.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/item_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String keyword = '';
  String selectedCategory = '全部';

  List<LostItem> filterItems(List<LostItem> items) {
    final key = keyword.trim().toLowerCase();

    return items.where((item) {
      final matchKeyword = key.isEmpty ||
          item.title.toLowerCase().contains(key) ||
          item.category.toLowerCase().contains(key) ||
          item.location.toLowerCase().contains(key) ||
          item.type.toLowerCase().contains(key) ||
          item.description.toLowerCase().contains(key);

      final matchCategory =
          selectedCategory == '全部' || item.category == selectedCategory;

      return matchKeyword && matchCategory;
    }).toList();
  }

  Future<void> logout() async {
    await AuthService().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('校園失物招領'),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<List<LostItem>>(
        stream: FirestoreService().getItems(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('讀取失敗：${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = filterItems(snapshot.data!);

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                '你好，${user?.email ?? '使用者'}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                '校園失物招領',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 18),
              TextField(
                onChanged: (value) {
                  setState(() => keyword = value);
                },
                decoration: InputDecoration(
                  hintText: '搜尋失物，例如：學生證、錢包、雨傘',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: keyword.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            setState(() => keyword = '');
                          },
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: AppConstants.categories.length,
                  separatorBuilder: (_, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = AppConstants.categories[index];
                    return ChoiceChip(
                      label: Text(category),
                      selected: selectedCategory == category,
                      onSelected: (_) {
                        setState(() => selectedCategory = category);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Text(
                keyword.isEmpty && selectedCategory == '全部'
                    ? '最新失物 / 拾獲物'
                    : '搜尋結果',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(
                    child: Text(
                      '目前沒有符合的資料',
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