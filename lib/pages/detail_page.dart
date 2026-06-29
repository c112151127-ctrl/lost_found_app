import 'package:flutter/material.dart';

import '../models/item.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';
import 'edit_item_page.dart';

class DetailPage extends StatefulWidget {
  final LostItem item;

  const DetailPage({
    super.key,
    required this.item,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late String status;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    status = widget.item.status;
  }

  Color getStatusColor() {
    if (status == '已歸還') return Colors.green;
    if (status == '待確認') return Colors.orange;
    return Colors.indigo;
  }

  Future<void> updateStatus(String newStatus) async {
    setState(() => loading = true);

    try {
      await FirestoreService().updateStatus(
        itemId: widget.item.id,
        status: newStatus,
      );

      setState(() => status = newStatus);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('狀態已更新')),
      );
    } catch (e) {
      showMessage('更新失敗：$e');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> deleteItem() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('確認刪除'),
        content: const Text('確定要刪除這筆資料嗎？刪除後無法復原。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('刪除'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => loading = true);

    try {
      await FirestoreService().deleteItem(widget.item.id);

      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('資料已刪除')),
      );
    } catch (e) {
      showMessage('刪除失敗：$e');
    } finally {
      setState(() => loading = false);
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  String getDateText() {
    final date = widget.item.createdDate;
    if (date == null) return '未知時間';
    return '${date.year}/${date.month}/${date.day} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final isOwner = user?.uid == widget.item.ownerId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('物品詳細資料'),
        actions: [
          if (isOwner)
            IconButton(
              onPressed: loading
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditItemPage(item: widget.item),
                        ),
                      );
                    },
              icon: const Icon(Icons.edit),
            ),
          if (isOwner)
            IconButton(
              onPressed: loading ? null : deleteItem,
              icon: const Icon(Icons.delete),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: Colors.indigo.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(24),
            ),
            child: widget.item.imageUrl.isEmpty
                ? const Icon(
                    Icons.image,
                    size: 85,
                    color: Colors.indigo,
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.network(
                      widget.item.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          Text(
            widget.item.title,
            style: const TextStyle(
              fontSize: 31,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              Chip(
                label: Text(
                  status,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: getStatusColor(),
              ),
              Chip(label: Text(widget.item.type)),
              Chip(label: Text(widget.item.category)),
            ],
          ),
          const SizedBox(height: 22),
          infoTile(Icons.location_on, '地點', widget.item.location),
          infoTile(Icons.description, '描述', widget.item.description),
          infoTile(
            Icons.person,
            '發布者',
            widget.item.ownerEmail.isEmpty ? '未提供' : widget.item.ownerEmail,
          ),
          infoTile(Icons.access_time, '發布時間', getDateText()),
          if (isOwner) ...[
            const SizedBox(height: 20),
            const Text(
              '管理此資料',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(
                labelText: '更新狀態',
                prefixIcon: Icon(Icons.flag),
              ),
              items: AppConstants.statusList.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),
              onChanged: loading
                  ? null
                  : (value) {
                      if (value != null) updateStatus(value);
                    },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: loading ? null : deleteItem,
              icon: const Icon(Icons.delete),
              label: const Text('刪除這筆資料'),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
            ),
          ],
        ],
      ),
    );
  }

  Widget infoTile(IconData icon, String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}