import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminOrderScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        var orders = snapshot.data!.docs;
        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            var o = orders[index];
            return Card(
              margin: EdgeInsets.all(8),
              child: ListTile(
                title: Text('Đơn hàng: ${o.id}'),
                subtitle: Text('Trạng thái: ${o['status']}'),
              ),
            );
          },
        );
      },
    );
  }
}
