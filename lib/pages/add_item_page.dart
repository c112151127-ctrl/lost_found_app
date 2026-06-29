import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';

class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final titleController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();

  String type = '遺失';
  String category = '學生證';
  bool loading = false;

  Future<void> submit() async {
    final title = titleController.text.trim();
    final location = locationController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty || location.isEmpty || description.isEmpty) {
      showMessage('請完整填寫資料');
      return;
    }

    final user = AuthService().currentUser;

    if (user == null) {
      showMessage('請先登入');
      return;
    }

    setState(() => loading = true);

    try {
      await FirestoreService().createItem(
        title: title,
        type: type,
        category: category,
        location: location,
        description: description,
        ownerId: user.uid,
        ownerEmail: user.email ?? '',
      );

      clearForm();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('發布成功')),
      );
    } catch (e) {
      showMessage('新增失敗：$e');
    } finally {
      setState(() => loading = false);
    }
  }

  void clearForm() {
    titleController.clear();
    locationController.clear();
    descriptionController.clear();

    setState(() {
      type = '遺失';
      category = '學生證';
    });
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('新增失物 / 拾獲物'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            '發布資訊',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            '填寫物品資訊，幫助校園同學更快找到遺失物。',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 22),

          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: '遺失',
                label: Text('遺失物'),
                icon: Icon(Icons.search),
              ),
              ButtonSegment(
                value: '拾獲',
                label: Text('拾獲物'),
                icon: Icon(Icons.inventory_2),
              ),
            ],
            selected: {type},
            onSelectionChanged: (value) {
              setState(() => type = value.first);
            },
          ),

          const SizedBox(height: 18),

          CustomTextField(
            controller: titleController,
            label: '物品名稱',
            icon: Icons.label,
          ),

          const SizedBox(height: 18),

          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(
              labelText: '分類',
              prefixIcon: Icon(Icons.category),
            ),
            items: AppConstants.itemCategories.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => category = value!);
            },
          ),

          const SizedBox(height: 18),

          CustomTextField(
            controller: locationController,
            label: '地點',
            icon: Icons.location_on,
          ),

          const SizedBox(height: 18),

          CustomTextField(
            controller: descriptionController,
            label: '詳細描述',
            icon: Icons.description,
            maxLines: 4,
          ),

          const SizedBox(height: 28),

          CustomButton(
            text: '發布',
            icon: Icons.send,
            loading: loading,
            onPressed: submit,
          ),
        ],
      ),
    );
  }
}