import 'package:flutter/material.dart';

import '../models/item.dart';
import '../pages/detail_page.dart';

class ItemCard extends StatelessWidget {
  final LostItem item;

  const ItemCard({
    super.key,
    required this.item,
  });

  Color getStatusColor() {
    if (item.status == '已歸還') return Colors.green;
    if (item.status == '待確認') return Colors.orange;
    return Colors.indigo;
  }

  String getDateText() {
    final date = item.createdDate;
    if (date == null) return '未知時間';
    return '${date.year}/${date.month}/${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailPage(item: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: Colors.indigo.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: item.imageUrl.isEmpty
                    ? const Icon(Icons.image, size: 38, color: Colors.indigo)
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('📍 ${item.location}'),
                    const SizedBox(height: 4),
                    Text('${item.type}｜${item.category}｜${getDateText()}'),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  item.status,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: getStatusColor(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}