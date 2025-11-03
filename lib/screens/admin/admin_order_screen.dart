import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  _AdminOrderScreenState createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  String _selectedStatus = 'Tất cả';
  final List<String> statusOptions = [
    'Tất cả', 
    'Chờ xác nhận', 
    'Đã xác nhận', 
    'Đã đóng gói', 
    'Đang giao', 
    'Đã giao', 
    'Đã hủy'
  ];

  // Hàm truy vấn tất cả đơn hàng (không giới hạn theo userId)
  Stream<QuerySnapshot> _getAllOrders() {
    Query query = FirebaseFirestore.instance.collection('orders');

    if (_selectedStatus != 'Tất cả') {
      query = query.where('status', isEqualTo: _selectedStatus);
    }
    
    // ✅ ĐỒNG BỘ: Sắp xếp theo 'createdAt' (Giống User)
    return query.orderBy('createdAt', descending: true).snapshots();
  }

  // Hàm cập nhật trạng thái đơn hàng và giả định gửi thông báo
  Future<void> _updateOrderStatus(String orderId, String newStatus, String userId) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Đã cập nhật trạng thái đơn hàng $orderId thành $newStatus. Cloud Function sẽ tự động gửi thông báo cho user $userId');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã cập nhật đơn hàng $orderId thành "$newStatus"')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi cập nhật đơn hàng: $e')),
        );
      }
    }
  }

  // Hàm hiển thị hộp thoại xác nhận và cập nhật
  void _showStatusUpdateDialog(String orderId, String currentStatus, String userId) {
    String? statusChange;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cập nhật trạng thái đơn hàng'),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateDialog) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Đơn hàng: $orderId', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Trạng thái hiện tại: $currentStatus'),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Chọn trạng thái mới',
                    border: OutlineInputBorder(),
                  ),
                  value: statusChange,
                  items: statusOptions.where((s) => s != 'Tất cả')
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setStateDialog(() {
                      statusChange = value;
                    });
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              if (statusChange != null) {
                Navigator.pop(ctx);
                _updateOrderStatus(orderId, statusChange!, userId);
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  // Hàm format tiền tệ (Đồng bộ với User)
  String _formatCurrency(num amount) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return formatter.format(amount);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Đã giao':
        return Colors.green;
      case 'Đang giao':
      case 'Đã đóng gói':
        return Colors.blue;
      case 'Chờ xác nhận':
        return Colors.orange;
      case 'Đã hủy':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ------------------------- BUILD METHOD -------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Quản Lý Đơn Hàng', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFEE4D2D),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(onPressed: () => setState(() {}), icon: const Icon(Icons.refresh)),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Lọc trạng thái',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.filter_list, color: Color(0xFFEE4D2D)),
              ),
              value: _selectedStatus,
              items: statusOptions.map((String status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedStatus = newValue!;
                });
              },
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getAllOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Lỗi tải đơn hàng: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          }

          final orders = snapshot.data!.docs;

          if (orders.isEmpty) {
            return Center(
              child: Text(
                _selectedStatus == 'Tất cả' 
                    ? 'Chưa có đơn hàng nào trong hệ thống.'
                    : 'Không tìm thấy đơn hàng với trạng thái "${_selectedStatus}".',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            itemCount: orders.length,
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            itemBuilder: (context, index) {
              final orderDoc = orders[index];
              final orderId = orderDoc.id;
              final orderData = orderDoc.data() as Map<String, dynamic>;
              
              // ⭐️ ÁNH XẠ DỮ LIỆU ĐỒNG BỘ: Dùng 'createdAt' và 'total'
              final orderDate = (orderData['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
              final totalAmount = orderData['total'] ?? 0;
              
              final status = orderData['status'] ?? 'Chờ xác nhận';
              final userId = orderData['userId'] ?? 'N/A';
              
              // Giả sử bạn lưu tên khách hàng là 'userName'
              final customerName = orderData['userName'] ?? 'Khách hàng (ID: $userId)';

              return _buildOrderCard(orderId, orderDate, totalAmount, status, customerName, userId);
            },
          );
        },
      ),
    );
  }

  // Card hiển thị thông tin đơn hàng
  Widget _buildOrderCard(String orderId, DateTime orderDate, num totalAmount, String status, String customerName, String userId) {
    final statusColor = _getStatusColor(status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Đơn hàng: #$orderId', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            
            // Thông tin chi tiết
            _buildInfoRow(Icons.person_outline, 'Khách hàng', customerName),
            _buildInfoRow(Icons.calendar_today, 'Ngày đặt', DateFormat('dd/MM/yyyy HH:mm').format(orderDate)),
            _buildInfoRow(Icons.attach_money, 'Tổng tiền', _formatCurrency(totalAmount)),

            const SizedBox(height: 12),

            // Nút Thao tác
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => _showStatusUpdateDialog(orderId, status, userId),
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Cập nhật Trạng thái'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEE4D2D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text('$label: ', style: TextStyle(color: Colors.grey[700])),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}