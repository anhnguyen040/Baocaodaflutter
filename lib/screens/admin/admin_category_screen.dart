import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminCategoryScreen extends StatefulWidget {
  const AdminCategoryScreen({super.key});

  @override
  _AdminCategoryScreenState createState() => _AdminCategoryScreenState();
}

class _AdminCategoryScreenState extends State<AdminCategoryScreen> {
  final CollectionReference categoriesRef = 
      FirebaseFirestore.instance.collection('categories');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản Lý Danh Mục', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: categoriesRef.orderBy('name').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi tải dữ liệu: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = snapshot.data!.docs;

          if (categories.isEmpty) {
            return const Center(child: Text('Chưa có danh mục nào.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final categoryDoc = categories[index];
              final data = categoryDoc.data() as Map<String, dynamic>;
              
              return _buildCategoryCard(categoryDoc.id, data);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(context),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryCard(String categoryId, Map<String, dynamic> data) {
    final name = data['name'] ?? 'Không tên';
    final count = data['productCount'] ?? 0;
    final imageUrl = data['imageUrl'] as String?;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: imageUrl != null && imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholderIcon(),
                )
              : _buildPlaceholderIcon(),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Sản phẩm: $count'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Nút Chỉnh sửa
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showAddEditDialog(context, categoryId: categoryId, initialData: data),
            ),
            // Nút Xóa
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteCategory(context, categoryId, name),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPlaceholderIcon() {
      return Container(
        width: 50,
        height: 50,
        color: Colors.grey[200],
        child: const Icon(Icons.category, color: Colors.grey, size: 30),
      );
  }

  // Phương thức thêm/chỉnh sửa danh mục
  void _showAddEditDialog(BuildContext context, {String? categoryId, Map<String, dynamic>? initialData}) {
    final nameController = TextEditingController(text: initialData?['name'] ?? '');
    final imageController = TextEditingController(text: initialData?['imageUrl'] ?? '');
    final isEditing = categoryId != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Chỉnh Sửa Danh Mục' : 'Thêm Danh Mục Mới'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Tên Danh Mục'),
            ),
            TextField(
              controller: imageController,
              decoration: const InputDecoration(labelText: 'URL Hình Ảnh (Tùy chọn)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              Navigator.pop(context);
              
              if (isEditing) {
                await _updateCategory(categoryId!, nameController.text.trim(), imageController.text.trim());
              } else {
                await _addCategory(nameController.text.trim(), imageController.text.trim());
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
            child: Text(isEditing ? 'Lưu' : 'Thêm'),
          ),
        ],
      ),
    );
  }

  // CRUD: Create (Thêm)
  Future<void> _addCategory(String name, String imageUrl) async {
    try {
      await categoriesRef.add({
        'name': name,
        'imageUrl': imageUrl,
        'productCount': 0, // Khởi tạo bằng 0
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm danh mục thành công!')));
      }
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
  }

  // CRUD: Update (Cập nhật)
  Future<void> _updateCategory(String id, String name, String imageUrl) async {
    try {
      await categoriesRef.doc(id).update({
        'name': name,
        'imageUrl': imageUrl,
      });
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật danh mục thành công!')));
      }
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
  }
  
  // CRUD: Delete (Xóa)
  Future<void> _deleteCategory(BuildContext context, String id, String name) async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc muốn xóa danh mục "$name"? (Lưu ý: Bạn nên cập nhật sản phẩm thuộc danh mục này trước khi xóa)'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: const Text('Xóa'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        try {
          await categoriesRef.doc(id).delete();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa danh mục.')));
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi khi xóa: $e')));
          }
        }
      }
  }
}