import 'package:flutter/material.dart';

class Exercise5UIFixes extends StatefulWidget {
  const Exercise5UIFixes({super.key});

  @override
  State<Exercise5UIFixes> createState() => _Exercise5UIFixesState();
}

class _Exercise5UIFixesState extends State<Exercise5UIFixes> {
  int _counter = 0;
  DateTime? _selectedDate;

  final List<String> _movies = ['Movie A', 'Movie B', 'Movie C', 'Movie D'];

  Future<void> _openDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise 5 – Common UI Fixes')),
      // Fix 2: SingleChildScrollView tránh overflow
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FIX 1: ListView inside Column dùng Expanded
            _sectionTitle('Fix 1: ListView inside Column using Expanded'),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: _movies.length,
                      itemBuilder: (context, index) => ListTile(
                        leading: const Icon(Icons.movie, color: Colors.blue),
                        title: Text(_movies[index]),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 32),

            // FIX 2: SingleChildScrollView
            _sectionTitle('Fix 2: Overflow fixed using SingleChildScrollView'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: const Text(
                'Toàn bộ body được bọc trong SingleChildScrollView.\n'
                'Nội dung sẽ không bị overflow dù màn hình nhỏ.',
              ),
            ),

            const Divider(height: 32),

            // FIX 3: setState()
            _sectionTitle('Fix 3: State update using setState()'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Counter: $_counter', style: const TextStyle(fontSize: 18)),
                ElevatedButton(
                  onPressed: () => setState(() => _counter++),
                  child: const Text('Increment'),
                ),
              ],
            ),

            const Divider(height: 32),

            // FIX 4: DatePicker từ valid context
            _sectionTitle('Fix 4: DatePicker from valid widget tree'),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _openDatePicker,
              icon: const Icon(Icons.calendar_today),
              label: const Text('Open Date Picker (Fixed)'),
            ),
            if (_selectedDate != null) ...[
              const SizedBox(height: 8),
              Text(
                'Selected: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
    );
  }
}
