import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/widgets.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: '📈 Analytics & Reports',
            subtitle: 'Barangay performance overview',
            trailing: Row(
              children: [
                OutlineBtn(label: '📅 This Year', small: true),
                const SizedBox(width: 8),
                PrimaryBtn(label: '⬇ Export Report', small: true),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Top stat row
          GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 16, mainAxisSpacing: 16,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.1,
            children: const [
              StatCard(icon: '📋', value: '1,248', label: 'Total Requests YTD', change: '↑ 18% vs last year', iconBg: Color(0xFFFFFBEB)),
              StatCard(icon: '✅', value: '1,089', label: 'Documents Issued', change: '87.3% fulfillment rate', iconBg: Color(0xFFECFDF5)),
              StatCard(icon: '⏱️', value: '1.8 days', label: 'Avg. Processing Time', change: '↓ 0.4 days improved', iconBg: Color(0xFFE0F2FE)),
              StatCard(icon: '😊', value: '94.2%', label: 'Satisfaction Rate', change: '↑ 2.1% this quarter', iconBg: Color(0xFFF5F3FF)),
            ],
          ),
          const SizedBox(height: 24),

          // Charts row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: CardContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: '📊 Monthly Request Volume'),
                      const SizedBox(height: 20),
                      SizedBox(height: 220, child: _MonthlyBarChart()),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: CardContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: '🥧 Doc Type Breakdown'),
                      const SizedBox(height: 20),
                      SizedBox(height: 220, child: _DocTypePieChart()),
                      const SizedBox(height: 16),
                      _PieLegend(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Second row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CardContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: '📉 Request Status Trends'),
                      const SizedBox(height: 20),
                      SizedBox(height: 200, child: _StatusLineChart()),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CardContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: '🏆 Top Document Types'),
                      const SizedBox(height: 14),
                      _TopDocTable(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Bar Chart ────────────────────────────────────────────────
class _MonthlyBarChart extends StatelessWidget {
  final data = const [42, 58, 65, 71, 88, 95, 102, 89, 76, 93, 105, 112];
  const _MonthlyBarChart();
  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 130,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true, reservedSize: 22,
            getTitlesWidget: (v, _) {
              const months = ['J','F','M','A','M','J','J','A','S','O','N','D'];
              final i = v.toInt();
              if (i < 0 || i >= months.length) return const SizedBox.shrink();
              return Text(months[i], style: AppText.dmSans(size: 10, color: AppColors.muted));
            },
          )),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32,
            getTitlesWidget: (v, _) => Text('${v.toInt()}', style: AppText.dmSans(size: 9, color: AppColors.muted)))),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 1)),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(12, (i) => BarChartGroupData(
          x: i,
          barRods: [BarChartRodData(
            toY: data[i].toDouble(),
            gradient: const LinearGradient(
              begin: Alignment.bottomCenter, end: Alignment.topCenter,
              colors: [AppColors.navy, AppColors.navy3],
            ),
            width: 16, borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
          )],
        )),
      ),
    );
  }
}

// ── Pie Chart ────────────────────────────────────────────────
class _DocTypePieChart extends StatelessWidget {
  const _DocTypePieChart();
  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        sectionsSpace: 3,
        centerSpaceRadius: 48,
        sections: [
          PieChartSectionData(value: 38, title: '38%', color: AppColors.navy, radius: 50, titleStyle: AppText.dmSans(size: 10, weight: FontWeight.w700, color: Colors.white)),
          PieChartSectionData(value: 24, title: '24%', color: AppColors.teal, radius: 50, titleStyle: AppText.dmSans(size: 10, weight: FontWeight.w700, color: Colors.white)),
          PieChartSectionData(value: 19, title: '19%', color: AppColors.gold2, radius: 50, titleStyle: AppText.dmSans(size: 10, weight: FontWeight.w700, color: Colors.white)),
          PieChartSectionData(value: 12, title: '12%', color: AppColors.green, radius: 50, titleStyle: AppText.dmSans(size: 10, weight: FontWeight.w700, color: Colors.white)),
          PieChartSectionData(value: 7, title: '7%', color: AppColors.muted, radius: 50, titleStyle: AppText.dmSans(size: 10, weight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}

class _PieLegend extends StatelessWidget {
  const _PieLegend();
  @override
  Widget build(BuildContext context) {
    final items = [
      ('Brgy. Clearance', AppColors.navy),
      ('Cert. of Residency', AppColors.teal),
      ('Indigency Cert.', AppColors.gold2),
      ('Business Permit', AppColors.green),
      ('Others', AppColors.muted),
    ];
    return Wrap(spacing: 12, runSpacing: 8, children: items.map((e) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: e.$2, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 5),
        Text(e.$1, style: AppText.dmSans(size: 11, color: AppColors.muted)),
      ],
    )).toList());
  }
}

// ── Line Chart ───────────────────────────────────────────────
class _StatusLineChart extends StatelessWidget {
  const _StatusLineChart();
  @override
  Widget build(BuildContext context) {
    LineChartBarData line(List<double> vals, Color c) => LineChartBarData(
      spots: List.generate(vals.length, (i) => FlSpot(i.toDouble(), vals[i])),
      isCurved: true, color: c, barWidth: 2,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: true, color: c.withValues(alpha: .06)),
    );
    return LineChart(LineChartData(
      gridData: FlGridData(show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 1)),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 22,
          getTitlesWidget: (v, _) {
            const m = ['J','F','M','A','M','J'];
            final i = v.toInt();
            if (i < 0 || i >= m.length) return const SizedBox.shrink();
            return Text(m[i], style: AppText.dmSans(size: 10, color: AppColors.muted));
          })),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
          getTitlesWidget: (v, _) => Text('${v.toInt()}', style: AppText.dmSans(size: 9, color: AppColors.muted)))),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineBarsData: [
        line([32,41,38,52,48,60], AppColors.navy),
        line([8,12,9,15,11,18], AppColors.amber),
        line([2,3,5,3,4,2], AppColors.red),
      ],
    ));
  }
}

// ── Top Doc Table ────────────────────────────────────────────
class _TopDocTable extends StatelessWidget {
  const _TopDocTable();
  final _data = const [
    ('Brgy. Clearance', 474, '38%', AppColors.navy),
    ('Cert. of Residency', 299, '24%', AppColors.teal),
    ('Indigency Cert.', 237, '19%', AppColors.gold2),
    ('Business Permit', 150, '12%', AppColors.green),
    ('Others', 87, '7%', AppColors.muted),
  ];
  @override
  Widget build(BuildContext context) {
    return Column(children: _data.map((e) => Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border, width: 1))),
      child: Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: e.$4, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Expanded(child: Text(e.$1, style: AppText.dmSans(size: 12))),
        Text('${e.$2}', style: AppText.dmSans(size: 12, weight: FontWeight.w600)),
        const SizedBox(width: 10),
        SizedBox(
          width: 44,
          child: Text(e.$3, style: AppText.dmSans(size: 11, color: AppColors.muted), textAlign: TextAlign.right),
        ),
      ]),
    )).toList());
  }
}
