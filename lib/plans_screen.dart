import 'package:flutter/material.dart';
import 'database_helper.dart';

/// Shows saved order plans (newest first), lets the user query plans for a
/// specific date, and edit or delete a plan.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  List<Map<String, dynamic>> _plans = [];
  String? _queryDate; // set when showing results for a single date

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  /// Loads all plans, ordered by date descending.
  Future<void> _loadAll() async {
    final plans = await DatabaseHelper.instance.getAllPlans();
    setState(() {
      _plans = plans;
      _queryDate = null;
    });
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Picks a date and shows only the plans saved for that date.
  Future<void> _queryByDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) return;
    final dateStr = _formatDate(picked);
    final plans = await DatabaseHelper.instance.getPlansByDate(dateStr);
    setState(() {
      _plans = plans;
      _queryDate = dateStr;
    });
    if (plans.isEmpty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No order plan found for $dateStr')),
      );
    }
  }

  Future<void> _refresh() async {
    if (_queryDate == null) {
      _loadAll();
    } else {
      final plans = await DatabaseHelper.instance.getPlansByDate(_queryDate!);
      setState(() => _plans = plans);
    }
  }

  Future<void> _deletePlan(int id) async {
    await DatabaseHelper.instance.deletePlan(id);
    _refresh();
  }

  /// Opens a dialog to edit a plan's date and target cost.
  Future<void> _editPlan(Map<String, dynamic> plan) async {
    final dateController = TextEditingController(text: plan['date']);
    final targetController =
    TextEditingController(text: plan['target'].toString());

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit plan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dateController,
              decoration:
              const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
            ),
            TextField(
              controller: targetController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Target cost'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final date = dateController.text.trim();
              final target = double.tryParse(targetController.text.trim());
              if (date.isEmpty || target == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Enter a date and a valid target')),
                );
                return;
              }
              await DatabaseHelper.instance.updatePlan(
                plan['id'], date, target,
                plan['total'] as double, plan['items'] as String,
              );
              if (context.mounted) Navigator.pop(context);
              _refresh();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        Text(_queryDate == null ? 'Order Plans' : 'Plans for $_queryDate'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Query by date',
            onPressed: _queryByDate,
          ),
          if (_queryDate != null)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Show all plans',
              onPressed: _loadAll,
            ),
        ],
      ),
      body: _plans.isEmpty
          ? const Center(child: Text('No order plans yet.'))
          : ListView.builder(
        itemCount: _plans.length,
        itemBuilder: (context, i) {
          final plan = _plans[i];
          return Card(
            margin:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text(
                '${plan['date']}   •   Total \$${(plan['total'] as double).toStringAsFixed(2)} / Target \$${(plan['target'] as double).toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(plan['items'] as String),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _editPlan(plan),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deletePlan(plan['id'] as int),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}