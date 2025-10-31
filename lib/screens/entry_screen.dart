import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../helpers/db_helper.dart';
import '../helpers/notification_helper.dart';

class EntryScreen extends StatefulWidget {
  @override
  _EntryScreenState createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  // 1. Usamos un 'int' para el ánimo seleccionado (1 a 5)
  int _selectedMood = 3;
  final _activitiesController = TextEditingController();

  // 2. Lista de actividades seleccionadas
  final List<String> _commonActivities = [
    'Trabajo',
    'Ejercicio',
    'Familia',
    'Comida',
    'Dormir',
    'Amigos',
  ];
  final Set<String> _selectedActivities = {};

  // 3. Mapa de iconos de ánimo
  final Map<int, IconData> _moodIcons = {
    1: Icons.sentiment_very_dissatisfied,
    2: Icons.sentiment_dissatisfied,
    3: Icons.sentiment_neutral,
    4: Icons.sentiment_satisfied,
    5: Icons.sentiment_very_satisfied,
  };

  final Map<int, Color> _moodColors = {
    1: Colors.red.shade700,
    2: Colors.orange.shade700,
    3: Colors.amber.shade700,
    4: Colors.lightGreen.shade700,
    5: Colors.green.shade700,
  };

  void _saveEntry() {
    // Añadir actividad del textfield si no está vacía
    if (_activitiesController.text.isNotEmpty) {
      _selectedActivities.add(_activitiesController.text);
    }

    if (_selectedMood == 0) return;

    final newEntry = MoodEntry(
      moodRating: _selectedMood,
      // Unimos las actividades con comas
      activities: _selectedActivities.join(','),
      date: DateTime.now(),
    );

    DBHelper.insert(newEntry);
    NotificationHelper.cancelAllNotifications();
    NotificationHelper.scheduleNotification();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('¡Registro guardado!'),
        backgroundColor: Colors.green,
      ),
    );

    // Limpiar campos después de guardar
    _activitiesController.clear();
    setState(() {
      _selectedMood = 3;
      _selectedActivities.clear();
    });
  }

  // 4. Widget para construir el selector de ánimo
  Widget _buildMoodSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _moodIcons.entries.map((entry) {
        final int rating = entry.key;
        final IconData icon = entry.value;
        final bool isSelected = _selectedMood == rating;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedMood = rating;
            });
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.all(isSelected ? 16 : 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? _moodColors[rating]?.withOpacity(0.15)
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: isSelected ? 48 : 40,
              color: isSelected ? _moodColors[rating] : Colors.grey.shade600,
            ),
          ),
        );
      }).toList(),
    );
  }

  // 5. Widget para los chips de actividades
  Widget _buildActivityChips() {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: _commonActivities.map((activity) {
        final isSelected = _selectedActivities.contains(activity);
        return FilterChip(
          label: Text(activity),
          selected: isSelected,
          onSelected: (bool selected) {
            setState(() {
              if (selected) {
                _selectedActivities.add(activity);
              } else {
                _selectedActivities.remove(activity);
              }
            });
          },
          selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
          checkmarkColor: Theme.of(context).primaryColor,
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('¿Cómo estás hoy?'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).textTheme.bodyMedium?.color,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Tu estado de ánimo',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 24),
              _buildMoodSelector(),
              SizedBox(height: 40),
              Text(
                '¿Qué hiciste hoy?',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              _buildActivityChips(),
              SizedBox(height: 20),
              TextField(
                controller: _activitiesController,
                decoration: InputDecoration(
                  labelText: 'Añadir otra actividad...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.add),
                    onPressed: () {
                      if (_activitiesController.text.isNotEmpty) {
                        setState(() {
                          _selectedActivities.add(_activitiesController.text);
                          _activitiesController.clear();
                        });
                      }
                    },
                  ),
                ),
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: _saveEntry,
                child: Text('Guardar Registro'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  textStyle: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
