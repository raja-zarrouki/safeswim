import 'package:flutter/material.dart';

class CaloriesCalculator extends StatefulWidget {
  @override
  _CaloriesCalculatorState createState() => _CaloriesCalculatorState();
}

class _CaloriesCalculatorState extends State<CaloriesCalculator> {
  final _weightController = TextEditingController();
  final _durationController = TextEditingController();
  String _selectedStroke = 'Freestyle (Moderate)';
  double _caloriesBurned = 0.0;

  final Map<String, double> _metValues = {
    'Freestyle (Moderate)': 6.0,
    'Freestyle (Vigorous)': 8.0,
    'Butterfly': 13.8,
    'Backstroke': 9.5,
    'Breaststroke': 10.3,
  };

  void _calculateCalories() {
    final double weight = double.tryParse(_weightController.text) ?? 0.0;
    final double duration = double.tryParse(_durationController.text) ?? 0.0;
    final double met = _metValues[_selectedStroke] ?? 0.0;

    setState(() {
      _caloriesBurned = met * weight * (duration / 60); // Duration in hours
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calories Calculator'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Weight (kg)',
              ),
            ),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Duration (minutes)',
              ),
            ),
            DropdownButton<String>(
              value: _selectedStroke,
              onChanged: (String? newValue) {
                setState(() {
                  _selectedStroke = newValue!;
                });
              },
              items: _metValues.keys.map((String stroke) {
                return DropdownMenuItem<String>(
                  value: stroke,
                  child: Text(stroke),
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _calculateCalories,
              child: Text('Calculate Calories'),
            ),
            SizedBox(height: 20),
            Text(
              'Calories Burned: $_caloriesBurned',
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: CaloriesCalculator(),
  ));
}
