import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  Stream<QuerySnapshot> _getUserOrders() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .orderBy('orderDate', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử đơn hàng'),
        backgroundColor: const Color(0xFFEE4D2D),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getUserOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Bạn chưa có đơn hàng nào.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            );
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final orderData = orders[index].data() as Map<String, dynamic>;
              final orderDate = (orderData['orderDate'] as Timestamp).toDate();
              final totalAmount = orderData['totalAmount'] ?? 0;
              final status = orderData['status'] ?? 'Chờ xác nhận';

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text('Tổng tiền: ${totalAmount.toStringAsFixed(0)} đ'),
                  subtitle: Text(
                    'Ngày đặt: ${orderDate.toLocal().toString().substring(0, 16)}\n'
                    'Trạng thái: $status',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Bạn có thể điều hướng sang chi tiết đơn hàng khi bấm vào
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
