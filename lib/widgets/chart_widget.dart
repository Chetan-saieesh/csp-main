import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/report_data.dart';
import '../services/report_service.dart';

class ChartWidget extends StatelessWidget {
  final ReportData reportData;
  final String chartType;

  const ChartWidget({
    super.key,
    required this.reportData,
    required this.chartType,
  });

  @override
  Widget build(BuildContext context) {
    switch (chartType) {
      case 'bar':
        return _buildBarChart();
      case 'pie':
        return _buildPieChart();
      case 'line':
        return _buildLineChart();
      default:
        return _buildBarChart();
    }
  }

  Widget _buildBarChart() {
    final chartData = ReportService.getChartData(
      startDate: reportData.startDate,
      endDate: reportData.endDate,
      chartType: 'bar',
    );

    return SizedBox(
      height: 300,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: chartData.isNotEmpty
              ? chartData
                      .map((e) => e['value'] as double)
                      .reduce((a, b) => a > b ? a : b) *
                  1.2
              : 100,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipBgColor: Colors.blueGrey.withValues(alpha: 0.8),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final item = chartData[group.x];
                return BarTooltipItem(
                  '${item['name']}\n${item['value']} ${item['unit']}',
                  const TextStyle(color: Colors.white),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (double value, TitleMeta meta) {
                  if (value.toInt() < chartData.length) {
                    final item = chartData[value.toInt()];
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        item['name'] as String,
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: 1,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: chartData.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: item['value'] as double,
                  color: _getColorFromHex(item['color'] as String),
                  width: 20,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    final chartData = ReportService.getChartData(
      startDate: reportData.startDate,
      endDate: reportData.endDate,
      chartType: 'pie',
    );

    return SizedBox(
      height: 300,
      child: PieChart(
        PieChartData(
          pieTouchData: PieTouchData(
            touchCallback: (FlTouchEvent event, pieTouchResponse) {},
          ),
          borderData: FlBorderData(show: false),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: chartData.map((item) {
            return PieChartSectionData(
              color: _getColorFromHex(item['color'] as String),
              value: item['value'] as double,
              title: '${item['percentage'].toStringAsFixed(1)}%',
              radius: 50,
              titleStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLineChart() {
    final chartData = ReportService.getChartData(
      startDate: reportData.startDate,
      endDate: reportData.endDate,
      chartType: 'line',
    );

    if (chartData.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.show_chart_rounded, size: 48, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No data available for line chart',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // Create multiple lines for different grocery items
    final List<LineChartBarData> lineBarsData = [];
    final List<Color> colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];

    // Get unique grocery items from the data
    final Set<String> itemNames = {};
    for (var dayData in chartData) {
      for (var key in dayData.keys) {
        if (key != 'date' && key != 'day') {
          itemNames.add(key);
        }
      }
    }

    int colorIndex = 0;
    for (String itemName in itemNames) {
      final spots = <FlSpot>[];
      for (int i = 0; i < chartData.length; i++) {
        final dayData = chartData[i];
        final value = dayData[itemName] as double? ?? 0.0;
        spots.add(FlSpot(i.toDouble(), value));
      }

      if (spots.isNotEmpty) {
        lineBarsData.add(
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: colors[colorIndex % colors.length],
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: false,
            ),
          ),
        );
        colorIndex++;
      }
    }

    if (lineBarsData.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.show_chart_rounded, size: 48, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No data available for line chart',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    // Calculate max Y value
    double maxY = 0;
    for (var lineBar in lineBarsData) {
      for (var spot in lineBar.spots) {
        if (spot.y > maxY) maxY = spot.y;
      }
    }

    return SizedBox(
      height: 300,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            show: true,
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (double value, TitleMeta meta) {
                  if (value.toInt() < chartData.length) {
                    final item = chartData[value.toInt()];
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        item['day'] as String? ?? '${value.toInt() + 1}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: true),
          minX: 0,
          maxX: (chartData.length - 1).toDouble(),
          minY: 0,
          maxY: maxY * 1.2,
          lineBarsData: lineBarsData,
        ),
      ),
    );
  }

  Color _getColorFromHex(String hexColor) {
    hexColor = hexColor.replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF$hexColor';
    }
    return Color(int.parse(hexColor, radix: 16));
  }
}
