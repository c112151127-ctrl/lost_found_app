import 'package:flutter/material.dart';

import '../models/item.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';

class EditItemPage extends StatefulWidget {
  final LostItem item;

  const EditItemPage({
    super.key,
    required this.item,
  });

  @override
  State<EditItemPage> createState() => _EditItemPageState();
}

class _EditItemPageState extends State<EditItemPage> {
  late TextEditingController titleController;
  late TextEditingController locationController;
  late TextEditingController descriptionController;

  late String type;
  late String category;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.item.title);
    locationController = TextEditingController(text: widget.item.location);
    descriptionController = TextEditingController(text: widget.item.description);
    type = widget.item.type;
    category = widget.item.category;
  }

  Future<void> updateItem() async {
    final title = titleController.text.trim();
    final location = locationController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty || location.isEmpty || description.isEmpty) {
      showMessage('請完整填寫資料');
      return;
    }

    setState(() => loading = true);

    try {
      await FirestoreService().updateItem(
        itemId: widget.item.id,
        title: title,
        type: type,
        category: category,
        location: location,
        description: description,
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('資料已更新')),
      );
    } catch (e) {
      showMessage('更新失敗：$e');
    } finally {
      setState(() => loading = false);
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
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
        title: const Text('編輯資料'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            '修改發布資料',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 22),
          CustomTextField(
            controller: titleController,
            label: '物品名稱',
            icon: Icons.label,
          ),
          const SizedBox(height: 18),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: '遺失', label: Text('遺失物')),
              ButtonSegment(value: '拾獲', label: Text('拾獲物')),
            ],
            selected: {type},
            onSelectionChanged: (value) {
              setState(() => type = value.first);
            },
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(
              labelText: '分類',
              prefixIcon: Icon(Icons.category),
            ),
            items: AppConstants.itemCategories.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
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
            text: '儲存修改',
            icon: Icons.save,
            loading: loading,
            onPressed: updateItem,
          ),
        ],
      ),
    );
  }
}