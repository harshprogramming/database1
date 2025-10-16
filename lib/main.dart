import 'package:flutter/material.dart';
import 'database_helper.dart';

final db = DatabaseHelper();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await db.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SQFlite Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _id = TextEditingController();
  List<Map<String, dynamic>> _rows = [];

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _id.dispose();
    super.dispose();
  }

  Future<void> _insert() async {
    final name = _name.text.trim();
    final age = int.tryParse(_age.text.trim());
    if (name.isEmpty || age == null) {
      _snack('Enter valid name and age');
      return;
    }
    final id = await db.insert({
      DatabaseHelper.columnName: name,
      DatabaseHelper.columnAge: age,
    });
    _snack('Inserted id=$id');
    await _queryAll();
  }

  Future<void> _queryAll() async {
    final rows = await db.queryAllRows();
    setState(() => _rows = rows);
  }

  Future<void> _update() async {
    final id = int.tryParse(_id.text.trim());
    final name = _name.text.trim();
    final age = int.tryParse(_age.text.trim());
    if (id == null || name.isEmpty || age == null) {
      _snack('Enter id, name, and age');
      return;
    }
    final count = await db.update({
      DatabaseHelper.columnId: id,
      DatabaseHelper.columnName: name,
      DatabaseHelper.columnAge: age,
    });
    _snack('Updated $count row(s)');
    await _queryAll();
  }

  Future<void> _delete() async {
    final id = int.tryParse(_id.text.trim());
    if (id == null) {
      _snack('Enter a valid ID to delete');
      return;
    }
    final count = await db.delete(id);
    _snack('Deleted $count row(s)');
    await _queryAll();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('sqflite — Local Storage')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _id,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'ID',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _name,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _age,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Age',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(onPressed: _insert, child: const Text('Insert')),
                      ElevatedButton(onPressed: _queryAll, child: const Text('Query All')),
                      ElevatedButton(onPressed: _update, child: const Text('Update')),
                      ElevatedButton(onPressed: _delete, child: const Text('Delete by ID')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _rows.isEmpty
                    ? const Center(child: Text('No rows to display'))
                    : ListView.separated(
                  itemCount: _rows.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final r = _rows[i];
                    return ListTile(
                      title: Text('${r[DatabaseHelper.columnName]} (age ${r[DatabaseHelper.columnAge]})'),
                      subtitle: Text('id: ${r[DatabaseHelper.columnId]}'),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
