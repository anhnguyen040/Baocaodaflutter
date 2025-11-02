import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_category_screen.dart'; // Đã thêm import

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: RefreshIndicator(
        onRefresh: () async {
          // Reload data
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header với gradient
              _buildHeader(),

              // Thống kê nhanh
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thống kê tổng quan',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Grid thống kê
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.3,
                      children: [
                        _buildModernStatCard(
                          title: 'Sản phẩm',
                          value: '120',
                          icon: Icons.inventory_2_outlined,
                          color: Colors.purple,
                          trend: '+12%',
                          trendUp: true,
                        ),
                        // Thẻ thống kê Danh mục
                        _buildModernStatCard(
                          title: 'Danh mục',
                          value: '15',
                          icon: Icons.category_outlined,
                          color: Colors.pink,
                          trend: '+3%',
                          trendUp: true,
                        ),
                        _buildModernStatCard(
                          title: 'Đơn hàng',
                          value: '85',
                          icon: Icons.shopping_cart_outlined,
                          color: Colors.blue,
                          trend: '+8%',
                          trendUp: true,
                        ),
                        _buildModernStatCard(
                          title: 'Doanh thu',
                          value: '45M',
                          icon: Icons.trending_up,
                          color: Colors.green,
                          trend: '+23%',
                          trendUp: true,
                        ),
                        _buildModernStatCard(
                          title: 'Khách hàng',
                          value: '320',
                          icon: Icons.people_outline,
                          color: Colors.orange,
                          trend: '+5%',
                          trendUp: true,
                        ),
                        // Thẻ thống kê bổ sung
                        _buildModernStatCard(
                          title: 'Tỷ lệ C.Đổi',
                          value: '2.5%',
                          icon: Icons.swap_vert,
                          color: Colors.teal,
                          trend: '-0.1%',
                          trendUp: false,
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Hoạt động gần đây
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Hoạt động gần đây',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.arrow_forward, size: 16),
                          label: const Text('Xem tất cả'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Danh sách hoạt động (Ví dụ)
                    _buildActivityCard(
                      icon: Icons.shopping_bag,
                      iconColor: Colors.green,
                      title: 'Đơn hàng mới #DH001',
                      subtitle: 'Nguyễn Văn A đã đặt hàng',
                      time: '5 phút trước',
                    ),
                    const SizedBox(height: 12),
                    _buildActivityCard(
                      icon: Icons.person_add,
                      iconColor: Colors.blue,
                      title: 'Khách hàng mới',
                      subtitle: 'Trần Thị B đã đăng ký',
                      time: '15 phút trước',
                    ),
                    const SizedBox(height: 12),
                    _buildActivityCard(
                      icon: Icons.inventory,
                      iconColor: Colors.orange,
                      title: 'Sản phẩm mới',
                      subtitle: 'Thêm "Bộ bàn ghế gỗ"',
                      time: '1 giờ trước',
                    ),
                    const SizedBox(height: 12),
                    _buildActivityCard(
                      icon: Icons.star,
                      iconColor: Colors.amber,
                      title: 'Đánh giá mới',
                      subtitle: 'Sản phẩm "Tủ quần áo" - 5 sao',
                      time: '2 giờ trước',
                    ),

                    const SizedBox(height: 32),

                    // Quick actions
                    const Text(
                      'Thao tác nhanh',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionButton(
                            icon: Icons.add_box,
                            label: 'Thêm sản phẩm',
                            color: Colors.green,
                            onTap: () {
                              // Action to navigate to Add Product Screen
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickActionButton(
                            icon: Icons.receipt_long,
                            label: 'Xem đơn hàng',
                            color: Colors.blue,
                            onTap: () {
                              // Action to navigate to Order Screen
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionButton(
                            icon: Icons.analytics,
                            label: 'Thống kê',
                            color: Colors.purple,
                            onTap: () {
                              // Action to navigate to Stats Screen
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Nút Thao tác nhanh cho Danh mục
                        Expanded(
                          child: _buildQuickActionButton(
                            icon: Icons.category,
                            label: 'Quản lý Danh mục',
                            color: Colors.pink,
                            onTap: () {
                              // Navigate to AdminCategoryScreen
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AdminCategoryScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.red.shade400,
            Colors.red.shade600,
            Colors.deepOrange.shade500,
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dashboard',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Quản lý tổng quan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.dashboard,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.white.withOpacity(0.9), size: 20),
                  const SizedBox(width: 12),
                  Text(
                    'Hôm nay: ${_getCurrentDate()}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.95),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    // Logic để ánh xạ Dart weekday (1-7) sang index của mảng (0-6)
    final dayIndex = now.weekday % 7; 
    return '${days[dayIndex]}, ${now.day}/${now.month}/${now.year}';
  }

  Widget _buildModernStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String trend,
    required bool trendUp,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: trendUp ? Colors.green.shade50 : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            trendUp ? Icons.arrow_upward : Icons.arrow_downward,
                            size: 12,
                            color: trendUp ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            trend,
                            style: TextStyle(
                              color: trendUp ? Colors.green : Colors.red,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
