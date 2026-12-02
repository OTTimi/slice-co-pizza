import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'plan_screen.dart';
import 'plans_screen.dart';

/// Menu screen: lists food items (add/edit/delete), opens the order planner
/// and the saved-plans screen.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<Map<String, dynamic>> _foods = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final foods = await DatabaseHelper.instance.getFoods();
    setState(() => _foods = foods);
  }

  Future<void> _showFoodDialog({Map<String, dynamic>? food}) async {
    final isEdit = food != null;
    final nameController = TextEditingController(text: food?['name'] ?? '');
    final costController =
    TextEditingController(text: isEdit ? food['cost'].toString() : '');

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit item' : 'Add item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: costController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Cost'),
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
              final name = nameController.text.trim();
              final cost = double.tryParse(costController.text.trim());
              if (name.isEmpty || cost == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Enter a name and a valid cost')),
                );
                return;
              }
              if (isEdit) {
                await DatabaseHelper.instance.updateFood(food['id'], name, cost);
              } else {
                await DatabaseHelper.instance.addFood(name, cost);
              }
              if (context.mounted) Navigator.pop(context);
              _load();
            },
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteFood(Map<String, dynamic> food) async {
    await DatabaseHelper.instance.deleteFood(food['id']);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🍕 Slice & Co. Menu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            tooltip: 'Plan an order',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlanScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'View order plans',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlansScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFoodDialog(),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: _foods.length,
        itemBuilder: (context, i) {
          final food = _foods[i];
          return ListTile(
            leading: const Text('🍕', style: TextStyle(fontSize: 22)),
            title: Text(food['name']),
            subtitle: Text('\$${food['cost'].toStringAsFixed(2)}'),
            onTap: () => _showFoodDialog(food: food),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteFood(food),
            ),
          );
        },
      ),
    );
  }
}