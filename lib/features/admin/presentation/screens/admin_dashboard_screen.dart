import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_theme.dart';

// Providers for admin stats
final totalUsersProvider = FutureProvider<int>((ref) async {
  final snapshot = await FirebaseFirestore.instance.collection('users').get();
  return snapshot.docs.length;
});

final activeUsersProvider = FutureProvider<int>((ref) async {
  final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .where('lastActive', isGreaterThan: Timestamp.fromDate(sevenDaysAgo))
      .get();
  return snapshot.docs.length;
});

final totalMealPlansProvider = FutureProvider<int>((ref) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('meal_plan_templates')
      .get();
  return snapshot.docs.length;
});

final activeSubscriptionsProvider = FutureProvider<int>((ref) async {
  final users = await FirebaseFirestore.instance.collection('users').get();
  int count = 0;

  for (final user in users.docs) {
    final subscriptions = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.id)
        .collection('meal_plan_subscriptions')
        .get();

    for (final sub in subscriptions.docs) {
      if (sub.data()['isActive'] == true) {
        count++;
      }
    }
  }

  return count;
});

final recentUsersProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .orderBy('createdAt', descending: true)
      .limit(5)
      .get();

  return snapshot.docs.map((doc) {
    final data = doc.data();
    final name = data['name']?.toString();
    final email = data['email']?.toString();

    // Use email username as fallback if name is empty or null
    final displayName = (name != null && name.isNotEmpty)
        ? name
        : (email?.split('@')[0] ?? 'User');

    return {
      'id': doc.id,
      'name': displayName,
      'email': email ?? '',
      'createdAt':
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    };
  }).toList();
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalUsers = ref.watch(totalUsersProvider);
    final activeUsers = ref.watch(activeUsersProvider);
    final totalMealPlans = ref.watch(totalMealPlansProvider);
    final activeSubscriptions = ref.watch(activeSubscriptionsProvider);
    final recentUsers = ref.watch(recentUsersProvider);

    return Container(
      color: Colors.grey.shade100,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Responsive padding
          final padding = constraints.maxWidth > 600 ? 24.0 : 16.0;

          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dashboard',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Welcome back, Admin',
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today, size: 16, color: Colors.black87),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _formatDate(DateTime.now()),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,                                  color: Colors.black87,                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Stats Cards
                LayoutBuilder(
                  builder: (context, constraints) {
                    // Calculate card width based on available space
                    double cardWidth;
                    if (constraints.maxWidth >= 1200) {
                      // 4 columns on large screens
                      cardWidth = (constraints.maxWidth - (3 * 16)) / 4;
                    } else if (constraints.maxWidth >= 600) {
                      // 2 columns on medium screens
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
                            context,
                            'Total Users',
                            totalUsers.when(
                              data: (count) => count.toString(),
                              loading: () => '...',
                              error: (_, __) => 'Error',
                            ),
                            Icons.people,
                            Colors.blue,
                            totalUsers.isLoading,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _buildStatCard(
                            context,
                            'Active Users',
                            activeUsers.when(
                              data: (count) => count.toString(),
                              loading: () => '...',
                              error: (_, __) => 'Error',
                            ),
                            Icons.people_alt,
                            Colors.green,
                            activeUsers.isLoading,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _buildStatCard(
                            context,
                            'Meal Plans',
                            totalMealPlans.when(
                              data: (count) => count.toString(),
                              loading: () => '...',
                              error: (_, __) => 'Error',
                            ),
                            Icons.restaurant_menu,
                            Colors.orange,
                            totalMealPlans.isLoading,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _buildStatCard(
                            context,
                            'Active Subscriptions',
                            activeSubscriptions.when(
                              data: (count) => count.toString(),
                              loading: () => '...',
                              error: (_, __) => 'Error',
                            ),
                            Icons.subscriptions,
                            Colors.purple,
                            activeSubscriptions.isLoading,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // Recent Users
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Recent Users',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              // TODO: Navigate to users screen
                            },
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      recentUsers.when(
                        data: (users) {
                          if (users.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Text(
                                  'No users yet',
                                  style: TextStyle(color: Colors.black87),
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: users.map((user) {
                              return _buildUserListItem(context, user);
                            }).toList(),
                          );
                        },
                        loading: () => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        error: (e, _) => Center(
                          child: Text(
                            'Error: $e',
                            style: const TextStyle(color: Colors.black87),
                          ),
                        ),
                      ),
                    ],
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
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    bool isLoading,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          isLoading
              ? const SizedBox(
                  height: 28,
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildUserListItem(BuildContext context, Map<String, dynamic> user) {
    final displayName = user['name']?.toString().isNotEmpty == true
        ? user['name']
        : (user['email']?.toString().split('@')[0] ?? 'User');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.primaryColor.withAlpha(51),
            child: Text(
              displayName[0].toUpperCase(),
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.black,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  user['email'],
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            _formatDate(user['createdAt']),
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
