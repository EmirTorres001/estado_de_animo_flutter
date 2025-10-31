import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/mood_entry.dart';

class MoodCharts extends StatelessWidget {
  final List<MoodEntry> entries;

  MoodCharts({required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(child: Text('No hay datos para mostrar gráficas.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // 1. Gráfica de Pastel en una Tarjeta
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Distribución de Ánimo',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(height: 16),
                SizedBox(height: 200, child: PieChart(_buildPieChartData())),
                SizedBox(height: 16),
                _buildPieChartLegend(),
              ],
            ),
          ),
        ),
        SizedBox(height: 16),

        // 2. Gráfica de Barras en una Tarjeta
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Promedio de Ánimo (Últ. 7 días)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(height: 16),
                SizedBox(height: 200, child: BarChart(_buildBarChartData())),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ... (El resto de las funciones _buildPieChartData y _buildBarChartData
  //      pueden quedar exactamente igual que antes, pero puedes ajustar los colores)

  // (Función de ejemplo para los colores de la gráfica)
  PieChartData _buildPieChartData() {
    Map<String, double> moodDistribution = {
      'Bajo (1-2)': 0,
      'Neutral (3)': 0,
      'Alto (4-5)': 0,
    };
    // ... (lógica de cálculo igual)
    for (var entry in entries) {
      if (entry.moodRating <= 2) {
        moodDistribution['Bajo (1-2)'] = moodDistribution['Bajo (1-2)']! + 1;
      } else if (entry.moodRating == 3) {
        moodDistribution['Neutral (3)'] = moodDistribution['Neutral (3)']! + 1;
      } else {
        moodDistribution['Alto (4-5)'] = moodDistribution['Alto (4-5)']! + 1;
      }
    }

    return PieChartData(
      sectionsSpace: 4,
      sections: moodDistribution.entries.map((e) {
        final double percentage = (e.value / entries.length) * 100;
        return PieChartSectionData(
          color: e.key == 'Bajo (1-2)'
              ? Colors.red.shade400
              : e.key == 'Neutral (3)'
              ? Colors.amber.shade500
              : Colors.green.shade400,
          value: e.value,
          title: '${percentage.toStringAsFixed(0)}%',
          radius: 80,
          titleStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      }).toList(),
    );
  }

  // 3. Widget de Leyenda para la Gráfica de Pastel
  Widget _buildPieChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(Colors.red.shade400, 'Bajo (1-2)'),
        SizedBox(width: 16),
        _buildLegendItem(Colors.amber.shade500, 'Neutral (3)'),
        SizedBox(width: 16),
        _buildLegendItem(Colors.green.shade400, 'Alto (4-5)'),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        SizedBox(width: 8),
        Text(text),
      ],
    );
  }

  // ... (La función _buildBarChartData y _getDayTitles se quedan igual)
  BarChartData _buildBarChartData() {
    // ... (lógica de cálculo igual)
    Map<int, List<int>> entriesByDay = {};
    for (var entry in entries.take(7)) {
      // Tomamos las últimas 7 entradas para simplificar
      final day = entry.date.weekday;
      if (!entriesByDay.containsKey(day)) {
        entriesByDay[day] = [];
      }
      entriesByDay[day]!.add(entry.moodRating);
    }

    List<BarChartGroupData> barGroups = [];
    for (int i = 1; i <= 7; i++) {
      double avgRating = 0;
      if (entriesByDay.containsKey(i)) {
        avgRating =
            entriesByDay[i]!.reduce((a, b) => a + b) / entriesByDay[i]!.length;
      }
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: avgRating,
              color: avgRating <= 2
                  ? Colors.red.shade400
                  : avgRating == 3
                  ? Colors.amber.shade500
                  : Colors.green.shade400,
              width: 20,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }
    // ... (El resto de BarChartData se queda igual)
    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      barGroups: barGroups,
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: 1,
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: _getDayTitles,
            reservedSize: 38,
          ),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: FlGridData(show: false),
      borderData: FlBorderData(show: false),
    );
  }

  Widget _getDayTitles(double value, TitleMeta meta) {
    const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 14);
    String text;
    switch (value.toInt()) {
      case 1:
        text = 'L';
        break;
      case 2:
        text = 'M';
        break;
      case 3:
        text = 'X';
        break;
      case 4:
        text = 'J';
        break;
      case 5:
        text = 'V';
        break;
      case 6:
        text = 'S';
        break;
      case 7:
        text = 'D';
        break;
      default:
        text = '';
        break;
    }
    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 16,
      child: Text(text, style: style),
    );
  }
}
