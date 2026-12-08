import 'dart:convert';

import 'package:flutter/material.dart';

import '../storage/packing_store.dart';
import '../theme.dart';

class PackingScreen extends StatefulWidget {
  const PackingScreen({super.key});

  @override
  State<PackingScreen> createState() => _PackingScreenState();
}

class _PackingScreenState extends State<PackingScreen> {
  List<PackingItem>? _items;
  final _newItemCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await PackingStore.load();
    if (!mounted) return;
    setState(() => _items = items);
  }

  @override
  void dispose() {
    _newItemCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final items = _items;
    if (items != null) await PackingStore.save(items);
  }

  void _toggle(PackingItem item) {
    setState(() => item.done = !item.done);
    _save();
  }

  void _add() {
    final label = _newItemCtrl.text.trim();
    if (label.isEmpty) return;
    setState(() {
      _items!.add(
        PackingItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          label: label,
          category: 'Misc',
        ),
      );
      _newItemCtrl.clear();
    });
    _save();
  }

  void _delete(PackingItem item) {
    setState(() => _items!.remove(item));
    _save();
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('List reset karein?'),
        content: const Text(
          'Saare tick hat jayenge aur default list wapas aa jayegi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nahi'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _items = PackingStore.defaults());
      _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Packing list'),
        actions: [
          IconButton(
            tooltip: 'Reset',
            onPressed: items == null ? null : _reset,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : _body(items),
    );
  }

  Widget _body(List<PackingItem> items) {
    final done = items.where((i) => i.done).length;
    final total = items.length;
    final progress = total == 0 ? 0.0 : done / total;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [kBrandDark, kBrand]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.luggage_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$done / $total saman pack ho gaya',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                total == 0 ? '' : '${(progress * 100).round()}% done',
                style: const TextStyle(color: Color(0xFFCFE7E0), fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kLine),
          ),
          child: Row(
            children: [
              const Icon(Icons.add_rounded, color: kBrand, size: 20),
              Expanded(
                child: TextField(
                  controller: _newItemCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Kuch aur add karein...',
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              IconButton(
                onPressed: _add,
                icon: const Icon(Icons.send_rounded, color: kBrand, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final category in PackingStore.categories)
          ..._categoryBlock(items, category),
      ],
    );
  }

  List<Widget> _categoryBlock(List<PackingItem> items, String category) {
    final list = items.where((i) => i.category == category).toList();
    if (list.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(left: 4, top: 8, bottom: 6),
        child: Text(
          category,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
      ),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: Column(
          children: [
            for (var i = 0; i < list.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 48, color: kSoft),
              ListTile(
                dense: true,
                leading: Checkbox(
                  value: list[i].done,
                  onChanged: (_) => _toggle(list[i]),
                ),
                title: Text(
                  list[i].label,
                  style: TextStyle(
                    fontSize: 13.5,
                    decoration: list[i].done
                        ? TextDecoration.lineThrough
                        : null,
                    color: list[i].done ? Colors.black38 : Colors.black87,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: Colors.black26,
                  ),
                  onPressed: () => _delete(list[i]),
                ),
                onTap: () => _toggle(list[i]),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}
