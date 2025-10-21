import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; 

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  int totalUsers = 0;
  int totalProducts = 0;
  int totalOrders = 0;
  double totalRevenue = 0.0;
  bool _isLoading = true;

  // Định dạng tiền tệ: VNĐ
  final currencyFormatter = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'VNĐ',
    decimalDigits: 0, // Không hiển thị số thập phân
  );

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    // 1. Fetch data
    final userSnap = await FirebaseFirestore.instance.collection('users').get();
    final productSnap = await FirebaseFirestore.instance.collection('products').get();
    final orderSnap = await FirebaseFirestore.instance.collection('orders').get();

    // 2. Calculate Revenue
    double revenue = 0.0;
    for (var doc in orderSnap.docs) {
      final data = doc.data();
      // Đảm bảo trường 'total' tồn tại và là kiểu số
      if (data.containsKey('total')) {
        // Ép kiểu an toàn hơn sang double, xử lý nếu nó là int hoặc double
        revenue += (data['total'] as num).toDouble();
      }
    }

    // 3. Update state
    if (mounted) {
      setState(() {
        totalUsers = userSnap.size;
        totalProducts = productSnap.size;
        totalOrders = orderSnap.size;
        totalRevenue = revenue;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Định dạng Doanh thu (ví dụ: 123.456.789 VNĐ)
    final formattedRevenue = currencyFormatter.format(totalRevenue);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê hệ thống'),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchStats,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.redAccent))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Tổng quan về kinh doanh',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const Divider(height: 30, thickness: 1.5),
                  _buildStatCard(
                    icon: Icons.attach_money,
                    title: 'Tổng Doanh thu',
                    // Sử dụng giá trị đã được định dạng
                    value: formattedRevenue, 
                    color: Colors.green.shade700,
                  ),
                  _buildStatCard(
                    icon: Icons.receipt,
                    title: 'Tổng Đơn hàng',
                    value: '$totalOrders',
                    color: Colors.blue.shade700,
                  ),
                  _buildStatCard(
                    icon: Icons.shopping_bag,
                    title: 'Tổng Sản phẩm',
                    value: '$totalProducts',
                    color: Colors.orange.shade700,
                  ),
                  _buildStatCard(
                    icon: Icons.people,
                    title: 'Tổng Người dùng',
                    value: '$totalUsers',
                    color: Colors.purple.shade700,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      color: color,
                      fontWeight: FontWeight.bold,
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
}
