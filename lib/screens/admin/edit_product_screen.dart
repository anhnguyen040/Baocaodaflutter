import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Định nghĩa một kiểu dữ liệu để truyền dữ liệu sản phẩm ban đầu
class ProductData {
  final String id;
  final String name;
  final double price;
  final int stock;
  final String description;
  final String imageUrl;
  final double rating;
  final String category;

  ProductData({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.category,
  });

  // Constructor để tạo đối tượng ProductData từ DocumentSnapshot
  factory ProductData.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductData(
      id: doc.id,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      stock: (data['stock'] ?? 0).toInt(),
      description: data['description'] ?? '',
      imageUrl: data['image_url'] ?? '',
      rating: (data['rating'] ?? 5.0).toDouble(),
      category: data['category'] ?? 'Khác',
    );
  }
}


class EditProductScreen extends StatefulWidget {
  final ProductData initialProduct; // Dữ liệu sản phẩm ban đầu cần chỉnh sửa

  const EditProductScreen({super.key, required this.initialProduct});

  @override
  _EditProductScreenState createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Khởi tạo Controllers với dữ liệu ban đầu
  late final TextEditingController nameController;
  late final TextEditingController priceController;
  late final TextEditingController stockController;
  late final TextEditingController descriptionController;
  late final TextEditingController imageUrlController;

  String? selectedRating;
  String? selectedCategory;
    
  final List<String> ratingOptions = ['1', '2', '3', '4', '5'];
  final List<String> categoryOptions = [
    'Điện tử',
    'Thời trang',
    'Thực phẩm',
    'Làm đẹp',
    'Đồ gia dụng',
    'Thể thao',
    'Sách',
    'Khác'
  ];
    
  bool _isSaving = false;
  bool _showImagePreview = false;

  @override
  void initState() {
    super.initState();
    // Gán dữ liệu ban đầu vào các controllers và state variables
    final initial = widget.initialProduct;
    nameController = TextEditingController(text: initial.name);
    priceController = TextEditingController(text: initial.price.toString());
    stockController = TextEditingController(text: initial.stock.toString());
    descriptionController = TextEditingController(text: initial.description);
    imageUrlController = TextEditingController(text: initial.imageUrl);

    selectedRating = initial.rating.toInt().toString();
    selectedCategory = initial.category;

    // Hiển thị trước ảnh nếu có URL
    _showImagePreview = initial.imageUrl.isNotEmpty && initial.imageUrl != 'https://placehold.co/600x400/EE4D2D/white?text=No+Image';
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descriptionController.dispose();
    imageUrlController.dispose();
    super.dispose();
  }

  // Thay đổi logic từ _saveProduct (thêm mới) thành _updateProduct (cập nhật)
  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Vui lòng điền đầy đủ thông tin'),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // CẬP NHẬT sản phẩm trong Firestore bằng ID
      await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.initialProduct.id) // Sử dụng ID của sản phẩm để cập nhật
          .update({
        'name': nameController.text.trim(),
        'price': double.parse(priceController.text.trim()),
        'stock': int.parse(stockController.text.trim()),
        'description': descriptionController.text.trim(),
        'image_url': imageUrlController.text.trim().isEmpty 
                     ? 'https://placehold.co/600x400/EE4D2D/white?text=No+Image'
                     : imageUrlController.text.trim(),
        'rating': double.parse(selectedRating!),
        'category': selectedCategory,
        'updated_at': FieldValue.serverTimestamp(), // Thêm trường updated_at
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Đã cập nhật sản phẩm thành công!'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context, true); // Trả về true để báo hiệu đã cập nhật
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Lỗi cập nhật: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _previewImage() {
    if (imageUrlController.text.trim().isNotEmpty) {
      setState(() {
        _showImagePreview = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text(
          'Chỉnh Sửa Sản Phẩm', // THAY ĐỔI TIÊU ĐỀ
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header với icon (THAY ĐỔI ICON và TEXT)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.deepOrange,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_note, // Icon chỉnh sửa
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Cập nhật thông tin sản phẩm', // Text chỉnh sửa
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Card Thông tin cơ bản
                    _buildSectionCard(
                      title: 'Thông Tin Cơ Bản',
                      icon: Icons.info_outline,
                      color: Colors.blue,
                      children: [
                        _buildStyledTextField(
                          controller: nameController,
                          labelText: 'Tên sản phẩm',
                          icon: Icons.inventory_2,
                          validatorText: 'Vui lòng nhập tên sản phẩm',
                        ),
                        const SizedBox(height: 16),
                        _buildStyledTextField(
                          controller: descriptionController,
                          labelText: 'Mô tả chi tiết',
                          icon: Icons.description,
                          maxLines: 4,
                          validatorText: 'Vui lòng nhập mô tả',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Card Giá & Kho
                    _buildSectionCard(
                      title: 'Giá & Kho Hàng',
                      icon: Icons.attach_money,
                      color: Colors.green,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildStyledTextField(
                                controller: priceController,
                                labelText: 'Giá bán (VNĐ)',
                                icon: Icons.money,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Nhập giá';
                                  }
                                  if (double.tryParse(v) == null || double.parse(v) <= 0) {
                                    return 'Giá > 0';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStyledTextField(
                                controller: stockController,
                                labelText: 'Số lượng',
                                icon: Icons.inventory,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Nhập SL';
                                  }
                                  if (int.tryParse(v) == null || int.parse(v) < 0) {
                                    return 'SL ≥ 0';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Card Phân loại
                    _buildSectionCard(
                      title: 'Phân Loại & Đánh Giá',
                      icon: Icons.category,
                      color: Colors.purple,
                      children: [
                        _buildDropdownField(
                          value: selectedCategory,
                          labelText: 'Danh mục',
                          icon: Icons.category,
                          items: categoryOptions,
                          onChanged: (value) {
                            setState(() {
                              selectedCategory = value;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildRatingSelector(),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Card Hình ảnh
                    _buildSectionCard(
                      title: 'Hình Ảnh Sản Phẩm',
                      icon: Icons.image,
                      color: Colors.orange,
                      children: [
                        _buildStyledTextField(
                          controller: imageUrlController,
                          labelText: 'URL Hình ảnh',
                          icon: Icons.link,
                          keyboardType: TextInputType.url,
                          hintText: 'https://example.com/image.jpg',
                          validatorText: null,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _previewImage,
                          icon: const Icon(Icons.visibility),
                          label: const Text('Xem trước hình ảnh'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade50,
                            foregroundColor: Colors.blue,
                            elevation: 0,
                          ),
                        ),
                        if (_showImagePreview && imageUrlController.text.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                imageUrlController.text.trim(),
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Không thể tải hình ảnh',
                                        style: TextStyle(color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Nút lưu
                    _buildSaveButton(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Các hàm build widget không thay đổi, chỉ thay đổi _buildSaveButton
  
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildStyledTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    String? validatorText,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? hintText,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: Icon(icon, color: Colors.deepOrange),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepOrange, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator ?? (v) {
        if (validatorText != null && (v == null || v.isEmpty)) {
          return validatorText;
        }
        return null;
      },
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String labelText,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon, color: Colors.deepOrange),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepOrange, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Vui lòng chọn $labelText' : null,
    );
  }

  Widget _buildRatingSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.star, color: Colors.deepOrange, size: 20),
            const SizedBox(width: 8),
            Text(
              'Đánh giá sản phẩm',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ratingOptions.map((rating) {
              final isSelected = selectedRating == rating;
              return InkWell(
                onTap: () {
                  setState(() {
                    selectedRating = rating;
                  });
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.deepOrange : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? Colors.deepOrange : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.star,
                        color: isSelected ? Colors.white : Colors.amber,
                        size: 20,
                      ),
                      Text(
                        rating,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // Thay đổi chức năng nút để gọi _updateProduct và đổi label
  Widget _buildSaveButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepOrange, Colors.orangeAccent],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrange.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isSaving ? null : _updateProduct, // GỌI HÀM CẬP NHẬT
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.save, size: 24), // ĐỔI ICON
                  SizedBox(width: 8),
                  Text(
                    'CẬP NHẬT SẢN PHẨM', // ĐỔI LABEL
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}