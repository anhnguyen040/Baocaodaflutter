import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_product_screen.dart';

// Đảm bảo bạn đã import ProductData và EditProductScreen từ file này
import 'edit_product_screen.dart'; // Giả sử ProductData nằm trong đây

class AdminProductScreen extends StatefulWidget {
  const AdminProductScreen({super.key});

  @override
  State<AdminProductScreen> createState() => _AdminProductScreenState();
}

class _AdminProductScreenState extends State<AdminProductScreen> {
  String _searchQuery = '';
  String _sortBy = 'created_at';
  bool _isGridView = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text(
          'Quản Lý Sản Phẩm',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildStatsCards(),
          Expanded(child: _buildProductList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Thêm sản phẩm'),
        onPressed: () async {
          // Sử dụng await để làm mới màn hình khi quay lại từ AddProductScreen
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductScreen()),
          );
          setState(() {}); 
        },
      ),
    );
  }

  // Thanh tìm kiếm (Không thay đổi)
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.deepOrange,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
        decoration: InputDecoration(
          hintText: 'Tìm kiếm sản phẩm...',
          hintStyle: const TextStyle(color: Colors.white70),
          prefixIcon: const Icon(Icons.search, color: Colors.white),
          filled: true,
          fillColor: Colors.white.withOpacity(0.2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  // Thống kê sản phẩm (Không thay đổi)
  Widget _buildStatsCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        final products = snapshot.data!.docs;
        final totalProducts = products.length;
        
        // Tính tổng giá trị kho
        double totalValue = 0;
        int totalStock = 0;
        
        for (var product in products) {
          final data = product.data() as Map<String, dynamic>;
          final price = (data['price'] as num?)?.toDouble() ?? 0;
          final stock = (data['stock'] as num?)?.toInt() ?? 0;
          totalValue += price * stock;
          totalStock += stock;
        }

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildStatCard(
                'Tổng SP',
                totalProducts.toString(),
                Icons.inventory,
                Colors.blue,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                'Tồn kho',
                totalStock.toString(),
                Icons.warehouse,
                Colors.green,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                'Giá trị',
                '${(totalValue / 1000000).toStringAsFixed(1)}M',
                Icons.attach_money,
                Colors.orange,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // Danh sách sản phẩm (Không thay đổi)
  Widget _buildProductList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .orderBy(_sortBy, descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          // ... (Phần hiển thị "Chưa có sản phẩm nào" không đổi)
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Chưa có sản phẩm nào',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddProductScreen()),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Thêm sản phẩm đầu tiên'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          );
        }

        final products = snapshot.data!.docs.where((product) {
          final data = product.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toString().toLowerCase();
          final description = (data['description'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery) || description.contains(_searchQuery);
        }).toList();

        if (products.isEmpty) {
          // ... (Phần hiển thị "Không tìm thấy sản phẩm" không đổi)
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Không tìm thấy sản phẩm',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return _isGridView
            ? _buildGridView(products)
            : _buildListView(products);
      },
    );
  }

  // Hiển thị dạng Grid (Sử dụng _buildProductDataFromSnapshot)
  Widget _buildGridView(List<QueryDocumentSnapshot> products) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final productId = product.id;
        final productData = product.data() as Map<String, dynamic>;
        
        // Tạo đối tượng ProductData tại đây để truyền vào onTap/onEdit
        final productDetail = _buildProductDataFromSnapshot(productId, productData);

        return _buildGridCard(productDetail, productData);
      },
    );
  }

  Widget _buildGridCard(ProductData productDetail, Map<String, dynamic> data) {
    final name = productDetail.name;
    final price = productDetail.price;
    final stock = productDetail.stock;
    final imageUrl = productDetail.imageUrl;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () => _showProductDetails(productDetail.id, data), // Vẫn dùng data map cho details
        borderRadius: BorderRadius.circular(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ... (Phần hiển thị hình ảnh không đổi)
             ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: Container(
                height: 120,
                width: double.infinity,
                color: Colors.grey[200],
                child: imageUrl.isNotEmpty && imageUrl != 'https://placehold.co/600x400/EE4D2D/white?text=No+Image'
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                      )
                    : _buildPlaceholderImage(),
              ),
            ),
            
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      '${price.toStringAsFixed(0)} đ',
                      style: const TextStyle(
                        color: Colors.deepOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2,
                          size: 14,
                          color: stock > 0 ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'SL: $stock',
                          style: TextStyle(
                            fontSize: 12,
                            color: stock > 0 ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Actions
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _navigateToEdit(productDetail), // Dùng ProductData
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: const Icon(Icons.edit, size: 20, color: Colors.blue),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 20, color: Colors.grey[300]),
                  Expanded(
                    child: InkWell(
                      onTap: () => _deleteProduct(context, productDetail.id, name),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: const Icon(Icons.delete, size: 20, color: Colors.red),
                      ),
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

  // Hiển thị dạng List (Sử dụng _buildProductDataFromSnapshot)
  Widget _buildListView(List<QueryDocumentSnapshot> products) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final productId = product.id;
        final productData = product.data() as Map<String, dynamic>;
        
        // Tạo đối tượng ProductData tại đây để truyền vào onTap/onEdit
        final productDetail = _buildProductDataFromSnapshot(productId, productData);

        return _buildListCard(productDetail, productData);
      },
    );
  }

  Widget _buildListCard(ProductData productDetail, Map<String, dynamic> data) {
    final name = productDetail.name;
    final price = productDetail.price;
    final stock = productDetail.stock;
    final description = productDetail.description;
    final imageUrl = productDetail.imageUrl;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () => _showProductDetails(productDetail.id, data), // Vẫn dùng data map cho details
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Hình ảnh
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[200],
                  child: imageUrl.isNotEmpty && imageUrl != 'https://placehold.co/600x400/EE4D2D/white?text=No+Image'
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                        )
                      : _buildPlaceholderImage(),
                ),
              ),
              const SizedBox(width: 12),

              // Thông tin
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (description.isNotEmpty)
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.deepOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${price.toStringAsFixed(0)} đ',
                            style: const TextStyle(
                              color: Colors.deepOrange,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: stock > 0
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.inventory_2,
                                size: 14,
                                color: stock > 0 ? Colors.green : Colors.red,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$stock',
                                style: TextStyle(
                                  color: stock > 0 ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _navigateToEdit(productDetail), // Dùng ProductData
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteProduct(context, productDetail.id, name),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Hàm chuyển đổi từ Map sang ProductData
  ProductData _buildProductDataFromSnapshot(String id, Map<String, dynamic> data) {
    return ProductData(
      id: id,
      name: data['name'] ?? 'Sản phẩm không tên',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      description: data['description'] ?? '',
      imageUrl: data['image_url'] ?? 'https://placehold.co/600x400/EE4D2D/white?text=No+Image',
      rating: (data['rating'] as num?)?.toDouble() ?? 5.0,
      category: data['category'] ?? 'Khác',
    );
  }
  
  // Placeholder image (Không thay đổi)
  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: const Icon(
        Icons.image_not_supported,
        size: 40,
        color: Colors.grey,
      ),
    );
  }

  // Hiển thị chi tiết sản phẩm (Cần sửa _navigateToEdit bên trong)
  void _showProductDetails(String productId, Map<String, dynamic> data) {
    final name = data['name'] ?? 'Sản phẩm không tên';
    final price = (data['price'] as num?)?.toDouble() ?? 0;
    final stock = (data['stock'] as num?)?.toInt() ?? 0;
    final description = data['description'] ?? 'Không có mô tả';
    final imageUrl = data['image_url'] as String?;
    final category = data['category'] ?? 'Chưa phân loại';
    final createdAt = data['created_at'] as Timestamp?;

    // Tạo ProductData tại đây để truyền vào nút Chỉnh sửa trong BottomSheet
    final productDetail = _buildProductDataFromSnapshot(productId, data);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) => Container(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: controller,
            children: [
              // ... (Phần hiển thị chi tiết không đổi)
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
               if (imageUrl != null && imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    imageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 200,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, size: 60),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildDetailRow(
                Icons.category,
                'Danh mục',
                category,
                Colors.purple,
              ),
              _buildDetailRow(
                Icons.attach_money,
                'Giá bán',
                '${price.toStringAsFixed(0)} đ',
                Colors.deepOrange,
              ),
              _buildDetailRow(
                Icons.inventory_2,
                'Tồn kho',
                '$stock sản phẩm',
                stock > 0 ? Colors.green : Colors.red,
              ),
              if (createdAt != null)
                _buildDetailRow(
                  Icons.calendar_today,
                  'Ngày tạo',
                  _formatDate(createdAt),
                  Colors.blue,
                ),
              const SizedBox(height: 16),
              Text(
                'Mô tả',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Actions (Sửa nút Chỉnh sửa để gọi _navigateToEdit với ProductData)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _navigateToEdit(productDetail); // TRUYỀN ProductData
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Chỉnh sửa'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _deleteProduct(context, productId, name);
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('Xóa'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ⭐️ HÀM _navigateToEdit ĐÃ ĐƯỢC CẬP NHẬT
  void _navigateToEdit(ProductData productDetail) async {
    // Sử dụng await để chờ kết quả từ màn hình chỉnh sửa
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProductScreen(
          initialProduct: productDetail, // TRUYỀN ĐỐI TƯỢNG REQUIRED
        ),
      ),
    );
    // Nếu kết quả là true (sản phẩm đã được cập nhật), làm mới danh sách
    if (result == true) {
      setState(() {});
    }
  }

  // Xóa sản phẩm (Không thay đổi)
  Future<void> _deleteProduct(
      BuildContext context, String productId, String productName) async {
    final confirm = await _showDeleteConfirmation(context, productName);
    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('products')
            .doc(productId)
            .delete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Đã xóa sản phẩm thành công'),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white),
                  const SizedBox(width: 8),
                  Text('Lỗi khi xóa: $e'),
                ],
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      }
    }
  }

  // ... (Các hàm _showDeleteConfirmation, _showSortDialog, _buildSortOption, _formatDate không đổi)
  Future<bool?> _showDeleteConfirmation(
      BuildContext context, String productName) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Xác nhận xóa'),
          ],
        ),
        content: Text('Bạn có chắc muốn xóa sản phẩm "$productName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.sort, color: Colors.deepOrange),
            SizedBox(width: 8),
            Text('Sắp xếp theo'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSortOption('Mới nhất', 'created_at'),
            _buildSortOption('Tên sản phẩm', 'name'),
            _buildSortOption('Giá', 'price'),
            _buildSortOption('Tồn kho', 'stock'),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String label, String value) {
    return ListTile(
      leading: Radio<String>(
        value: value,
        groupValue: _sortBy,
        onChanged: (val) {
          setState(() {
            _sortBy = val!;
          });
          Navigator.pop(context);
        },
      ),
      title: Text(label),
    );
  }

  String _formatDate(Timestamp timestamp) {
    DateTime date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }
}