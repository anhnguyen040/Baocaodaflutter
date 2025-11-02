import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final descriptionController = TextEditingController();
  final imageUrlController = TextEditingController();

  String? selectedRating = '5';
  
  // ⭐️ THAY ĐỔI: selectedCategory bây giờ sẽ giữ Category ID (String)
  String? selectedCategory; 
  
  final List<String> ratingOptions = ['1', '2', '3', '4', '5'];
  
  // ⚠️ categoryOptions tĩnh bị loại bỏ vì chúng ta dùng Firestore
  // final List<String> categoryOptions = ['Highend', 'Hàn Quốc', 'Trung Quốc']; 
  
  bool _isSaving = false;
  bool _showImagePreview = false;

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descriptionController.dispose();
    imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    // Thêm kiểm tra cho selectedCategory
    if (!_formKey.currentState!.validate() || selectedCategory == null) { 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Vui lòng điền đầy đủ thông tin và chọn Danh mục'),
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
      // 1. Thêm sản phẩm
      await FirebaseFirestore.instance.collection('products').add({
        'name': nameController.text.trim(),
        'price': double.parse(priceController.text.trim()),
        'stock': int.parse(stockController.text.trim()),
        'description': descriptionController.text.trim(),
        'image_url': imageUrlController.text.trim().isEmpty 
                     ? 'https://placehold.co/600x400/EE4D2D/white?text=No+Image'
                     : imageUrlController.text.trim(),
        'rating': double.parse(selectedRating!),
        'category_id': selectedCategory, // ⭐️ LƯU CATEGORY ID
        'created_at': FieldValue.serverTimestamp(),
      });
      
      // 2. Tăng productCount cho danh mục
      if (selectedCategory != null) {
          final categoryDoc = FirebaseFirestore.instance.collection('categories').doc(selectedCategory);
          // Sử dụng transaction để đảm bảo tính toàn vẹn dữ liệu
          await FirebaseFirestore.instance.runTransaction((transaction) async {
              final freshSnap = await transaction.get(categoryDoc);
              final currentCount = (freshSnap.data()?['productCount'] ?? 0) as int;
              transaction.update(categoryDoc, {'productCount': currentCount + 1});
          });
      }


      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Đã thêm sản phẩm thành công!'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Lỗi: $e')),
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
          'Thêm Sản Phẩm Mới',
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
            // Header với icon (Không đổi)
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
                      Icons.add_shopping_cart,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Thêm sản phẩm mới vào kho',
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
                    // Card Thông tin cơ bản (Không đổi)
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

                    // Card Giá & Kho (Không đổi)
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

                    // Card Phân loại (ĐÃ SỬA THÀNH StreamBuilder)
                    _buildSectionCard(
                      title: 'Phân Loại & Đánh Giá',
                      icon: Icons.category,
                      color: Colors.purple,
                      children: [
                        _buildCategoryDropdownField(), // ⭐️ Gọi hàm mới
                        const SizedBox(height: 16),
                        _buildRatingSelector(),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Card Hình ảnh (Không đổi)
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

                    // Nút lưu (Không đổi)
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

  // ⭐️ HÀM MỚI: Tải Danh mục từ Firestore
  Widget _buildCategoryDropdownField() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('categories').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Text('Lỗi tải danh mục: ${snapshot.error}');
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Text('Không tìm thấy danh mục. Vui lòng thêm danh mục trước.');
        }

        final categories = snapshot.data!.docs;
        
        // Tùy chỉnh danh sách options để DropdownButtonFormField sử dụng
        final List<DropdownMenuItem<String>> dropdownItems = categories.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final categoryName = data['name'] ?? 'Không tên';
          
          return DropdownMenuItem<String>(
            value: doc.id, // Giá trị được lưu là ID của danh mục
            child: Text(categoryName),
          );
        }).toList();

        return DropdownButtonFormField<String>(
          value: selectedCategory,
          decoration: InputDecoration(
            labelText: 'Danh mục',
            prefixIcon: const Icon(Icons.category, color: Colors.deepOrange),
            border: OutlineInputBorder(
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
          items: dropdownItems,
          onChanged: (value) {
            setState(() {
              selectedCategory = value; // Cập nhật Category ID
            });
          },
          validator: (value) => value == null ? 'Vui lòng chọn Danh mục' : null,
        );
      },
    );
  }

  // Các hàm tiện ích (Không đổi)
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    // ... (logic hàm này không đổi)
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
    // ... (logic hàm này không đổi)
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
  
  // Hàm _buildDropdownField gốc không còn được sử dụng trực tiếp cho danh mục
  // Nhưng tôi vẫn giữ các hàm hỗ trợ khác như _buildRatingSelector và _buildSaveButton
  
  Widget _buildRatingSelector() {
    // ... (logic hàm này không đổi)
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

  Widget _buildSaveButton() {
    // ... (logic hàm này không đổi)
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
        onPressed: _isSaving ? null : _saveProduct,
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
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'LƯU SẢN PHẨM',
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