import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Provider for analytics stats
final analyticsStatsProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final usersSnapshot = await FirebaseFirestore.instance
      .collection('users')
      .get();
  final templatesSnapshot = await FirebaseFirestore.instance
      .collection('meal_plan_templates')
      .get();

  // Calculate users by month (last 6 months)
  final now = DateTime.now();
  final usersByMonth = <String, int>{};

  for (var i = 5; i >= 0; i--) {
    final month = DateTime(now.year, now.month - i, 1);
    final monthKey = '${month.month}/${month.year}';
    usersByMonth[monthKey] = 0;
  }

  for (var doc in usersSnapshot.docs) {
    final data = doc.data();
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    if (createdAt != null) {
      final monthKey = '${createdAt.month}/${createdAt.year}';
      if (usersByMonth.containsKey(monthKey)) {
        usersByMonth[monthKey] = (usersByMonth[monthKey] ?? 0) + 1;
      }
    }
  }

  // Count templates by category
  final templatesByCategory = <String, int>{};
  for (var doc in templatesSnapshot.docs) {
    final category = doc.data()['category'] ?? 'other';
    templatesByCategory[category] = (templatesByCategory[category] ?? 0) + 1;
  }

  return {
    'totalUsers': usersSnapshot.docs.length,
    'totalTemplates': templatesSnapshot.docs.length,
    'usersByMonth': usersByMonth,
    'templatesByCategory': templatesByCategory,
  };
});

class AdminAnalyticsScreen extends ConsumerWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(analyticsStatsProvider);

    return Container(
      color: Colors.grey.shade100,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final padding = constraints.maxWidth > 600 ? 24.0 : 16.0;

          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analytics',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 24),

                statsAsync.when(
                  data: (stats) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Overview Cards
                        LayoutBuilder(
                          builder: (context, constraints) {
                            // Calculate card width based on available space
                            double cardWidth;
                            if (constraints.maxWidth >= 600) {
                              // 2 columns on medium+ screens
                              cardWidth = (constraints.maxWidth - 16) / 2;
                            } else {
                              // 1 column on small screens
                              cardWidth = constraints.maxWidth;
                            }

                            return Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                SizedBox(
                                  width: cardWidth,
                                  child: _buildStatCard(
                                    'Total Users',
                                    stats['totalUsers'].toString(),
                                    Icons.people,
                                    Colors.blue,
                                  ),
                                ),
                                SizedBox(
                                  width: cardWidth,
                                  child: _buildStatCard(
                                    'Total Templates',
                                    stats['totalTemplates'].toString(),
                                    Icons.restaurant_menu,
                                    Colors.orange,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // User Growth Chart
                        _buildChartCard(
                          'User Growth (Last 6 Months)',
                          _buildUserGrowthChart(stats['usersByMonth']),
                        ),
                        const SizedBox(height: 24),

                        // Templates by Category
                        _buildChartCard(
                          'Templates by Category',
                          _buildCategoryChart(stats['templatesByCategory']),
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (error, stack) => Center(
                    child: Text(
                      'Error loading analytics: $error',
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(String title, Widget chart) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          chart,
        ],
      ),
    );
  }

  Widget _buildUserGrowthChart(Map<String, int> data) {
    final maxValue = data.values.isEmpty
        ? 10
        : data.values.reduce((a, b) => a > b ? a : b);
    
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive chart height based on screen size
        final chartHeight = constraints.maxWidth < 400 ? 150.0 : 200.0;
        
        return Column(
          children: [
            SizedBox(
              height: chartHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: data.entries.map((entry) {
                  // Reserve space for text and spacing
                  final textHeight = constraints.maxWidth > 300 ? 20.0 : 0.0;
                  final availableBarHeight = chartHeight - textHeight;
                  final barHeight = maxValue > 0
                      ? (entry.value / maxValue) * availableBarHeight
                      : 0.0;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Only show value text if there's enough space
                          if (constraints.maxWidth > 300)
                            SizedBox(
                              height: 16,
                              child: Text(
                                entry.value.toString(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          if (constraints.maxWidth > 300) const SizedBox(height: 4),
                          Container(
                            height: barHeight.clamp(10, availableBarHeight),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.blue.shade400,
                                  Colors.blue.shade700,
                                ],
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            // Month labels with responsive sizing
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: data.keys.map((month) {
                  return Container(
                    width: (constraints.maxWidth - 40) / data.keys.length,
                    child: Text(
                      month.split('/')[0],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: constraints.maxWidth < 400 ? 10 : 11,
                        color: Colors.black54,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryChart(Map<String, int> data) {
    final colors = [
      Colors.green,
      Colors.purple,
      Colors.blue,
      Colors.teal,
      Colors.lime,
      Colors.orange,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: data.entries.toList().asMap().entries.map((entry) {
            final index = entry.key;
            final categoryEntry = entry.value;
            final color = colors[index % colors.length];
            final label = _getCategoryLabel(categoryEntry.key);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: constraints.maxWidth < 400 ? 13 : 14,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    categoryEntry.value.toString(),
                    style: TextStyle(
                      fontSize: constraints.maxWidth < 400 ? 14 : 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _getCategoryLabel(String category) {
    switch (category) {
      case 'weight_loss':
        return 'Weight Loss';
      case 'muscle_building':
        return 'Muscle Building';
      case 'maintain_weight':
        return 'Maintain Weight';
      case 'keto':
        return 'Keto';
      case 'vegetarian':
        return 'Vegetarian';
      case 'heart_healthy':
        return 'Heart Healthy';
      default:
        return 'Other';
    }
  }
}
