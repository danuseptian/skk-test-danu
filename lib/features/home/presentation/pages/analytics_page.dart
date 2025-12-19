import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/widgets/animated_widgets.dart';
import '../../../users/presentation/providers/user_list_controller.dart';

/// Analytics page with beautiful charts
class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  int _touchedPieIndex = -1;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final usersAsync = ref.watch(userListControllerProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: _buildAppBar(theme),
      body: usersAsync.when(
        data: (users) => _buildContent(theme, users.length),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme) {
    return AppBar(
      elevation: 0,
      backgroundColor: theme.colorScheme.surface,
      title: SlideInAnimation.fromTop(
        duration: const Duration(milliseconds: 400),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withValues(alpha: 0.2),
                    theme.colorScheme.tertiary.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.analytics_rounded,
                color: theme.colorScheme.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Analytics',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildContent(ThemeData theme, int totalUsers) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Cards
          SlideInAnimation.fromTop(
            child: _buildSummaryCards(theme, totalUsers),
          ),
          const SizedBox(height: 24),

          // User Growth Chart
          SlideInAnimation.fromLeft(
            delay: const Duration(milliseconds: 200),
            child: _buildChartCard(
              theme: theme,
              title: 'User Growth',
              subtitle: 'Monthly new registrations',
              icon: Icons.trending_up_rounded,
              iconColor: AppColors.success,
              child: SizedBox(height: 220, child: _buildLineChart(theme)),
            ),
          ),
          const SizedBox(height: 20),

          // User Distribution Pie Chart
          SlideInAnimation.fromRight(
            delay: const Duration(milliseconds: 300),
            child: _buildChartCard(
              theme: theme,
              title: 'User Distribution',
              subtitle: 'By account status',
              icon: Icons.pie_chart_rounded,
              iconColor: theme.colorScheme.primary,
              child: SizedBox(
                height: 220,
                child: Row(
                  children: [
                    Expanded(child: _buildPieChart(theme, totalUsers)),
                    _buildPieLegend(theme, totalUsers),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Activity Bar Chart
          SlideInAnimation.fromBottom(
            delay: const Duration(milliseconds: 400),
            child: _buildChartCard(
              theme: theme,
              title: 'Weekly Activity',
              subtitle: 'User logins per day',
              icon: Icons.bar_chart_rounded,
              iconColor: AppColors.warning,
              child: SizedBox(height: 220, child: _buildBarChart(theme)),
            ),
          ),
          const SizedBox(height: 20),

          // Radar Chart
          SlideInAnimation.fromLeft(
            delay: const Duration(milliseconds: 500),
            child: _buildChartCard(
              theme: theme,
              title: 'User Engagement',
              subtitle: 'Score by category',
              icon: Icons.radar_rounded,
              iconColor: AppColors.tertiary,
              child: SizedBox(height: 250, child: _buildRadarChart(theme)),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(ThemeData theme, int totalUsers) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.people_rounded,
            title: 'Total Users',
            value: totalUsers.toString(),
            trend: '+12%',
            trendUp: true,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            icon: Icons.person_add_rounded,
            title: 'New Today',
            value: '${Random().nextInt(10) + 1}',
            trend: '+5%',
            trendUp: true,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            icon: Icons.trending_up_rounded,
            title: 'Active',
            value: '${(totalUsers * 0.7).round()}',
            trend: '+8%',
            trendUp: true,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildChartCard({
    required ThemeData theme,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildLineChart(ThemeData theme) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 20,
              getDrawingHorizontalLine: (value) => FlLine(
                color: theme.colorScheme.outline.withValues(alpha: 0.1),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: 20,
                  getTitlesWidget: (value, meta) => Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  getTitlesWidget: (value, meta) {
                    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                    if (value.toInt() < months.length) {
                      return Text(
                        months[value.toInt()],
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                          fontSize: 11,
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  FlSpot(0, 20 * _animationController.value),
                  FlSpot(1, 35 * _animationController.value),
                  FlSpot(2, 28 * _animationController.value),
                  FlSpot(3, 50 * _animationController.value),
                  FlSpot(4, 42 * _animationController.value),
                  FlSpot(5, 65 * _animationController.value),
                ],
                isCurved: true,
                curveSmoothness: 0.35,
                color: theme.colorScheme.primary,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, bar, index) =>
                      FlDotCirclePainter(
                        radius: 5,
                        color: theme.colorScheme.surface,
                        strokeWidth: 3,
                        strokeColor: theme.colorScheme.primary,
                      ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary.withValues(alpha: 0.3),
                      theme.colorScheme.primary.withValues(alpha: 0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    return LineTooltipItem(
                      '${spot.y.toInt()} users',
                      TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
            minX: 0,
            maxX: 5,
            minY: 0,
            maxY: 80,
          ),
        );
      },
    );
  }

  Widget _buildPieChart(ThemeData theme, int totalUsers) {
    final active = (totalUsers * 0.65).round();
    final inactive = (totalUsers * 0.25).round();
    final pending = totalUsers - active - inactive;

    return PieChart(
      PieChartData(
        pieTouchData: PieTouchData(
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            setState(() {
              if (!event.isInterestedForInteractions ||
                  pieTouchResponse == null ||
                  pieTouchResponse.touchedSection == null) {
                _touchedPieIndex = -1;
                return;
              }
              _touchedPieIndex =
                  pieTouchResponse.touchedSection!.touchedSectionIndex;
            });
          },
        ),
        sections: [
          PieChartSectionData(
            value: active.toDouble(),
            title: '${(active / totalUsers * 100).round()}%',
            color: AppColors.success,
            radius: _touchedPieIndex == 0 ? 65 : 55,
            titleStyle: TextStyle(
              fontSize: _touchedPieIndex == 0 ? 16 : 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            value: inactive.toDouble(),
            title: '${(inactive / totalUsers * 100).round()}%',
            color: theme.colorScheme.error,
            radius: _touchedPieIndex == 1 ? 65 : 55,
            titleStyle: TextStyle(
              fontSize: _touchedPieIndex == 1 ? 16 : 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            value: pending.toDouble(),
            title: '${(pending / totalUsers * 100).round()}%',
            color: AppColors.warning,
            radius: _touchedPieIndex == 2 ? 65 : 55,
            titleStyle: TextStyle(
              fontSize: _touchedPieIndex == 2 ? 16 : 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
        centerSpaceRadius: 35,
        sectionsSpace: 3,
      ),
    );
  }

  Widget _buildPieLegend(ThemeData theme, int totalUsers) {
    final active = (totalUsers * 0.65).round();
    final inactive = (totalUsers * 0.25).round();
    final pending = totalUsers - active - inactive;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LegendItem(color: AppColors.success, label: 'Active', value: active),
        const SizedBox(height: 12),
        _LegendItem(
          color: theme.colorScheme.error,
          label: 'Inactive',
          value: inactive,
        ),
        const SizedBox(height: 12),
        _LegendItem(color: AppColors.warning, label: 'Pending', value: pending),
      ],
    );
  }

  Widget _buildBarChart(ThemeData theme) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: 100,
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  const days = [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                    'Sat',
                    'Sun',
                  ];
                  return BarTooltipItem(
                    '${days[group.x]}\n${rod.toY.toInt()} logins',
                    TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 35,
                  interval: 25,
                  getTitlesWidget: (value, meta) => Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                    return Text(
                      days[value.toInt()],
                      style: TextStyle(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 25,
              getDrawingHorizontalLine: (value) => FlLine(
                color: theme.colorScheme.outline.withValues(alpha: 0.1),
                strokeWidth: 1,
              ),
            ),
            barGroups: List.generate(7, (index) {
              final values = [45, 72, 58, 85, 65, 92, 78];
              final isWeekend = index >= 5;
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: values[index] * _animationController.value,
                    width: 22,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                    gradient: LinearGradient(
                      colors: isWeekend
                          ? [
                              AppColors.warning,
                              AppColors.warning.withValues(alpha: 0.7),
                            ]
                          : [
                              theme.colorScheme.primary,
                              theme.colorScheme.primary.withValues(alpha: 0.7),
                            ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildRadarChart(ThemeData theme) {
    return RadarChart(
      RadarChartData(
        radarShape: RadarShape.polygon,
        tickCount: 4,
        ticksTextStyle: TextStyle(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.0),
          fontSize: 10,
        ),
        tickBorderData: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
        gridBorderData: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
        radarBorderData: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.5),
          width: 2,
        ),
        titleTextStyle: TextStyle(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        getTitle: (index, angle) {
          const titles = [
            'Logins',
            'Profile',
            'Posts',
            'Likes',
            'Comments',
            'Shares',
          ];
          return RadarChartTitle(text: titles[index]);
        },
        dataSets: [
          RadarDataSet(
            fillColor: theme.colorScheme.primary.withValues(alpha: 0.2),
            borderColor: theme.colorScheme.primary,
            borderWidth: 2,
            entryRadius: 4,
            dataEntries: const [
              RadarEntry(value: 85),
              RadarEntry(value: 70),
              RadarEntry(value: 60),
              RadarEntry(value: 75),
              RadarEntry(value: 55),
              RadarEntry(value: 45),
            ],
          ),
          RadarDataSet(
            fillColor: AppColors.tertiary.withValues(alpha: 0.2),
            borderColor: AppColors.tertiary,
            borderWidth: 2,
            entryRadius: 4,
            dataEntries: const [
              RadarEntry(value: 60),
              RadarEntry(value: 50),
              RadarEntry(value: 80),
              RadarEntry(value: 55),
              RadarEntry(value: 70),
              RadarEntry(value: 65),
            ],
          ),
        ],
        titlePositionPercentageOffset: 0.2,
      ),
    );
  }
}

/// Summary card widget
class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String trend;
  final bool trendUp;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.trend,
    required this.trendUp,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                trendUp ? Icons.trending_up : Icons.trending_down,
                size: 14,
                color: trendUp ? AppColors.success : AppColors.error,
              ),
              const SizedBox(width: 4),
              Text(
                trend,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: trendUp ? AppColors.success : AppColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Legend item for pie chart
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int value;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$value users',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
