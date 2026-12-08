import 'package:flutter/material.dart';

import '../format.dart';
import '../models/trip.dart';
import '../storage/expense_store.dart';
import '../theme.dart';

class ExpensesScreen extends StatefulWidget {
  final TripPlan plan;

  const ExpensesScreen({super.key, required this.plan});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Expense>? _expenses;
  late final String _key = ExpenseStore.keyFor(widget.plan);
  final _quick = const ['Khana', 'Taxi', 'Ticket', 'Shopping', 'Hotel'];

  double get _spent => (_expenses ?? []).fold(0.0, (sum, e) => sum + e.amount);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await ExpenseStore.load(_key);
    if (!mounted) return;
    setState(() => _expenses = list);
  }

  Future<void> _save() async {
    final list = _expenses;
    if (list != null) await ExpenseStore.save(_key, list);
  }

  Future<void> _add([String? preset]) async {
    final result = await showDialog<Expense>(
      context: context,
      builder: (context) => _ExpenseDialog(preset: preset),
    );
    if (result == null) return;
    setState(() => _expenses!.add(result));
    _save();
  }

  void _delete(Expense expense) {
    setState(() => _expenses!.remove(expense));
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final list = _expenses;
    return Scaffold(
      appBar: AppBar(title: const Text('Kharche ka hisaab')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(),
        backgroundColor: kBrand,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Kharcha add'),
      ),
      body: list == null
          ? const Center(child: CircularProgressIndicator())
          : _body(list),
    );
  }

  Widget _body(List<Expense> list) {
    final budget = widget.plan.total;
    final spent = _spent;
    final left = budget - spent;
    final ratio = budget <= 0
        ? 0.0
        : (spent / budget).clamp(0.0, 1.0).toDouble();
    final over = spent > budget;
    final barColor = over ? const Color(0xFFDC2626) : kBrand;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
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
              const Text(
                'Budget',
                style: TextStyle(color: Color(0xFFCFE7E0), fontSize: 12),
              ),
              Text(
                money(budget),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    over ? const Color(0xFFFCA5A5) : Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Kharch: ${money(spent)}',
                    style: const TextStyle(color: Colors.white, fontSize: 12.5),
                  ),
                  const Spacer(),
                  Text(
                    over ? '${money(-left)} zada' : 'Bacha: ${money(left)}',
                    style: TextStyle(
                      color: over
                          ? const Color(0xFFFECACA)
                          : const Color(0xFFCFE7E0),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _quick
              .map(
                (label) => ActionChip(
                  label: Text('+ $label'),
                  onPressed: () => _add(label),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: kLine),
                  labelStyle: const TextStyle(fontSize: 12, color: kBrandDark),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        if (list.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kLine),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  size: 36,
                  color: Colors.black26,
                ),
                SizedBox(height: 8),
                Text(
                  'Abhi koi kharcha add nahi kiya.\nTrip ke dauran har kharch yahan likhein.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: Colors.black54),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kLine),
            ),
            child: Column(
              children: [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 16, color: kSoft),
                  ListTile(
                    dense: true,
                    leading: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: barColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        Icons.payments_rounded,
                        size: 17,
                        color: barColor,
                      ),
                    ),
                    title: Text(
                      list[i].label,
                      style: const TextStyle(fontSize: 13.5),
                    ),
                    subtitle: Text(
                      '${list[i].at.day}/${list[i].at.month}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          money(list[i].amount),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: Colors.black26,
                          ),
                          onPressed: () => _delete(list[i]),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (over) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Budget se zada kharch ho gaya. Agle din sasta option chunein — '
              'bus/local khana, ya hotel change karein.',
              style: TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
            ),
          ),
        ],
      ],
    );
  }
}

class _ExpenseDialog extends StatefulWidget {
  final String? preset;

  const _ExpenseDialog({this.preset});

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  late final TextEditingController _labelCtrl = TextEditingController(
    text: widget.preset ?? '',
  );
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _labelCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final label = _labelCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (label.isEmpty || amount == null || amount <= 0) return;
    Navigator.pop(
      context,
      Expense(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        label: label,
        amount: amount,
        at: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kharcha add karein'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _labelCtrl,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Kis cheez ka'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Kitna (₹)',
              prefixText: '₹ ',
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
