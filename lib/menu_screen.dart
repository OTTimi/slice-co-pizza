import 'package:flutter/material.dart';
import 'database_helper.dart';

/// Shows the Slice & Co. menu: the 20 food items and their costs from the database.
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

  /// Loads all food items from the database.
  Future<void> _load() async {
    final foods = await DatabaseHelper.instance.getFoods();
    setState(() => _foods = foods);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🍕 Slice & Co. Menu')),
      body: ListView.builder(
        itemCount: _foods.length,
        itemBuilder: (context, i) {
          final food = _foods[i];
          return ListTile(
            leading: const Text('🍕', style: TextStyle(fontSize: 22)),
            title: Text(food['name']),
            trailing: Text('\$${food['cost'].toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          );
        },
      ),
    );
  }
}