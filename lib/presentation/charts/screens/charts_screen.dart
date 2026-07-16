import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/category_icons.dart';
import '../../../core/utils/money.dart';
import '../../../data/repositories/expense_repository.dart';
import '../cubit/charts_cubit.dart';

class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChartsCubit(
        repository: context.read<ExpenseRepository>(),
      ),
      child: const _ChartsView(),
    );
  }
}

class _ChartsView extends StatelessWidget {
  const _ChartsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Charts')),
      body: BlocBuilder<ChartsCubit, ChartsState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '${DateFormat.MMMM().format(DateTime.now())} by category',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (state.categoryTotals.isEmpty)
                const _EmptyCard(text: 'No expenses this month yet')
              else ...[
                SizedBox(height: 220, child: _CategoryPie(state: state)),
                const SizedBox(height: 12),
                _PieLegend(state: state),
              ],
              const SizedBox(height: 28),
              Text('Last 6 months',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (state.trend.every((t) => t.total == 0))
                const _EmptyCard(text: 'Not enough history yet')
              else
                SizedBox(height: 220, child: _TrendLine(state: state)),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryPie extends StatelessWidget {
  final ChartsState state;
  const _CategoryPie({required this.state});

  @override
  Widget build(BuildContext context) {
    final total = state.monthTotal;

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 46,
        sections: state.categoryTotals.map((ct) {
          final percent = total == 0 ? 0.0 : ct.total / total * 100;
          return PieChartSectionData(
            value: ct.total,
            color: Color(ct.category.colorValue),
            radius: 60,
            title: percent >= 8 ? '${percent.toStringAsFixed(0)}%' : '',
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PieLegend extends StatelessWidget {
  final ChartsState state;
  const _PieLegend({required this.state});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: state.categoryTotals.map((ct) {
        final color = Color(ct.category.colorValue);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CategoryIcons.resolve(ct.category.iconKey),
                size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              '${ct.category.name} (${context.moneyShort(ct.total)})',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      }).toList(),
    );
  }
}

class _TrendLine extends StatelessWidget {
  final ChartsState state;
  const _TrendLine({required this.state});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spots = [
      for (var i = 0; i < state.trend.length; i++)
        FlSpot(i.toDouble(), state.trend[i].total),
    ];

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 44),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= state.trend.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateFormat.MMM().format(state.trend[index].month),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            color: scheme.primary,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: scheme.primary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String text;
  const _EmptyCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Center(child: Text(text)),
      ),
    );
  }
}
