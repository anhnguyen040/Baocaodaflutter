import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ??
          () {
            Navigator.pushNamed(context, '/productDetail', arguments: product);
          },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Stack( // Sử dụng Stack để đặt Badge lên trên ảnh
                  children: [
                    product.imageUrl.isNotEmpty 
                        ? Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            // height: double.infinity, // Không cần thiết khi dùng Expanded
                            errorBuilder: (context, error, stackTrace) {
                               return Container(
                                color: Colors.grey[200],
                                child: const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
                               );
                            },
                          )
                        : Container( 
                            color: Colors.grey[200],
                            child: const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
                          ),
                    
                    // ⭐️ BADGE HIỂN THỊ MÀU SẮC SẢN PHẨM (NƠI KHẮC PHỤC LỖI)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          // ✅ SỬ DỤNG product.colorValue.withOpacity(0.9)
                          color: product.colorValue.withOpacity(0.9),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4)
                          ]
                        ),
                        // Có thể thêm icon nhỏ để biểu thị màu
                        child: const Icon(Icons.circle, size: 10, color: Colors.white), 
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.price.toStringAsFixed(0)}₫',
                    style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      // ✅ Sử dụng product.colorValue cho Icon
                      Icon(Icons.star, size: 16, color: product.colorValue), 
                      const SizedBox(width: 4),
                      Text(
                        '${product.rating} | Đã bán ${product.sold}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.star, size: 14, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(product.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (product.imageUrl.startsWith('http')) {
      return Image.network(
        product.imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stack) {
          return Container(
            color: Colors.grey[200],
            child: const Center(child: Icon(Icons.broken_image, size: 48, color: Colors.grey)),
          );
        },
      );
    } else {
      return Image.asset(
        product.imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stack) {
          return Container(
            color: Colors.grey[200],
            child: const Center(child: Icon(Icons.broken_image, size: 48, color: Colors.grey)),
          );
        },
      );
    }
  }
}