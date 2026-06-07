import 'package:flutter/material.dart';

class Exercise2InputControls extends StatefulWidget {
  const Exercise2InputControls({super.key});

  @override
  State<Exercise2InputControls> createState() => _Exercise2InputControlsState();
}

class _Exercise2InputControlsState extends State<Exercise2InputControls> {
  double _sliderValue = 50;
  bool _switchValue = false;
  String? _selectedGenre;
  DateTime? _selectedDate;

  final List<String> _genres = ['Action', 'Comedy', 'Drama', 'Horror'];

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
      appBar: AppBar(title: const Text('Exercise 2 – Input Controls Demo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Slider
            const Text('Rating (Slider)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Slider(
              value: _sliderValue,
              min: 0,
              max: 100,
              divisions: 100,
              label: _sliderValue.round().toString(),
              onChanged: (v) => setState(() => _sliderValue = v),
            ),
            Text('Current value: ${_sliderValue.round()}'),
            const SizedBox(height: 24),

            // Switch
            const Text('Active (Switch)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SwitchListTile(
              title: const Text('Is movie active?'),
              value: _switchValue,
              onChanged: (v) => setState(() => _switchValue = v),
            ),
            const SizedBox(height: 24),

            // RadioListTile
            const Text('Genre (RadioListTile)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ..._genres.map((genre) => RadioListTile<String>(
                  title: Text(genre),
                  value: genre,
                  groupValue: _selectedGenre,
                  onChanged: (v) => setState(() => _selectedGenre = v),
                )),
            Text('Selected genre: ${_selectedGenre ?? 'None'}',
                style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 24),

            // DatePicker
            Center(
              child: ElevatedButton(
                onPressed: _openDatePicker,
                child: const Text('Open Date Picker'),
              ),
            ),
            if (_selectedDate != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Selected: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
