import 'package:flutter/material.dart';
import 'database_helper.dart';

/// Lets the user set a daily target cost, pick a date, and select food items
/// whose running total must stay within the target. The plan can then be saved.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final _targetController = TextEditingController();
  DateTime? _selectedDate;
  List<Map<String, dynamic>> _foods = [];
  final Set<int> _selectedIds = {}; // ids of chosen foods

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  Future<void> _loadFoods() async {
    final foods = await DatabaseHelper.instance.getFoods();
    setState(() => _foods = foods);
  }

  /// Total cost of the currently selected items.
  double get _total {
    double sum = 0;
    for (final food in _foods) {
      if (_selectedIds.contains(food['id'])) sum += food['cost'] as double;
    }
    return sum;
  }

  double get _target => double.tryParse(_targetController.text.trim()) ?? 0;

  /// Toggles an item, blocking it if it would push the total over the target.
  void _toggle(Map<String, dynamic> food, bool selected) {
    final id = food['id'] as int;
    final cost = food['cost'] as double;
    if (selected) {
      if (_target <= 0) return _snack('Enter a target cost first');
      if (_total + cost > _target) {
        return _snack(
            'That would exceed your target of \$${_target.toStringAsFixed(2)}');
      }
      setState(() => _selectedIds.add(id));
    } else {
      setState(() => _selectedIds.remove(id));
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Validates and saves the current plan to the database.
  Future<void> _savePlan() async {
    if (_target <= 0) return _snack('Enter a target cost');
    if (_selectedDate == null) return _snack('Pick a date');
    if (_selectedIds.isEmpty) return _snack('Select at least one item');

    final chosen = _foods.where((f) => _selectedIds.contains(f['id'])).toList();
    final itemsText = chosen
        .map((f) => '${f['name']} (\$${(f['cost'] as double).toStringAsFixed(2)})')
        .join(', ');
    final dateStr = _formatDate(_selectedDate!);

    await DatabaseHelper.instance.addPlan(dateStr, _target, _total, itemsText);
    if (mounted) {
      _snack('Order plan saved for $dateStr');
      setState(() {
        _selectedIds.clear();
        _targetController.clear();
        _selectedDate = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final overBudget = _target > 0 && _total > _target;
    return Scaffold(
      appBar: AppBar(title: const Text('Plan an Order')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _targetController,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Target cost per day',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(_selectedDate == null
                          ? 'No date selected'
                          : 'Date: ${_formatDate(_selectedDate!)}'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Pick date'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Total: \$${_total.toStringAsFixed(2)}'
                      '${_target > 0 ? '   Target: \$${_target.toStringAsFixed(2)}' : ''}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: overBudget ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: _foods.length,
              itemBuilder: (context, i) {
                final food = _foods[i];
                final selected = _selectedIds.contains(food['id']);
                return CheckboxListTile(
                  value: selected,
                  onChanged: (v) => _toggle(food, v ?? false),
                  title: Text(food['name']),
                  subtitle:
                  Text('\$${(food['cost'] as double).toStringAsFixed(2)}'),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _savePlan,
                child: const Text('Save order plan'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}