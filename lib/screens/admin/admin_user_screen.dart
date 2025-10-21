import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUserScreen extends StatefulWidget {
  @override
  _AdminUserScreenState createState() => _AdminUserScreenState();
}

class _AdminUserScreenState extends State<AdminUserScreen> {
  String _searchQuery = '';
  String _filterRole = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        title: Text(
          'Quản Lý Người Dùng',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
            },
          ),
          IconButton(
            icon: Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildStatsCards(),
          Expanded(child: _buildUserList()),
        ],
      ),
    );
  }

  // Thanh tìm kiếm
  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.only(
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
          hintText: 'Tìm kiếm theo email hoặc tên...',
          hintStyle: TextStyle(color: Colors.white70),
          prefixIcon: Icon(Icons.search, color: Colors.white),
          filled: true,
          fillColor: Colors.white.withOpacity(0.2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 0),
        ),
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  // Thống kê nhanh
  Widget _buildStatsCards() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (!snapshot.hasData) return SizedBox.shrink();
        
        var users = snapshot.data!.docs;
        int adminCount = users.where((u) => u['role'] == 'admin').length;
        int userCount = users.where((u) => u['role'] == 'user').length;
        
        return Container(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              _buildStatCard(
                'Tổng số',
                users.length.toString(),
                Icons.people,
                Colors.blue,
              ),
              SizedBox(width: 12),
              _buildStatCard(
                'Admin',
                adminCount.toString(),
                Icons.admin_panel_settings,
                Colors.orange,
              ),
              SizedBox(width: 12),
              _buildStatCard(
                'User',
                userCount.toString(),
                Icons.person,
                Colors.green,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String count, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            SizedBox(height: 8),
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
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

  // Danh sách người dùng
  Widget _buildUserList() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        var users = snapshot.data!.docs.where((user) {
          var email = (user['email'] ?? '').toString().toLowerCase();
          var name = (user['name'] ?? '').toString().toLowerCase();
          var role = user['role'] ?? 'user';
          
          bool matchesSearch = email.contains(_searchQuery) || 
                               name.contains(_searchQuery);
          bool matchesFilter = _filterRole == 'Tất cả' || role == _filterRole;
          
          return matchesSearch && matchesFilter;
        }).toList();

        if (users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('Không tìm thấy người dùng', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            var user = users[index];
            return _buildUserCard(user);
          },
        );
      },
    );
  }

  // Card người dùng
  Widget _buildUserCard(DocumentSnapshot user) {
    var data = user.data() as Map<String, dynamic>;
    String email = data['email'] ?? 'Chưa có email';
    String name = data['name'] ?? 'Người dùng';
    String role = data['role'] ?? 'user';
    String phone = data['phone'] ?? 'Chưa cập nhật';
    Timestamp? createdAt = data['createdAt'];
    
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () => _showUserDetails(user),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              _buildAvatar(name, role),
              SizedBox(width: 16),
              
              // Thông tin
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildRoleBadge(role),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.email, size: 14, color: Colors.grey),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            email,
                            style: TextStyle(color: Colors.grey[600], fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.phone, size: 14, color: Colors.grey),
                        SizedBox(width: 4),
                        Text(
                          phone,
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
                    if (createdAt != null)
                      Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                            SizedBox(width: 4),
                            Text(
                              _formatDate(createdAt),
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              
              // Actions
              Column(
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showEditDialog(user),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Avatar với chữ cái đầu
  Widget _buildAvatar(String name, String role) {
    String initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    Color bgColor = role == 'admin' ? Colors.orange : Colors.blue;
    
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: bgColor, width: 2),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: bgColor,
          ),
        ),
      ),
    );
  }

  // Badge vai trò
  Widget _buildRoleBadge(String role) {
    bool isAdmin = role == 'admin';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAdmin ? Colors.orange : Colors.green,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.admin_panel_settings : Icons.person,
            size: 12,
            color: Colors.white,
          ),
          SizedBox(width: 4),
          Text(
            isAdmin ? 'Admin' : 'User',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Hiển thị chi tiết người dùng
  void _showUserDetails(DocumentSnapshot user) {
    var data = user.data() as Map<String, dynamic>;
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            SizedBox(height: 20),
            Text(
              'Thông Tin Chi Tiết',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            _buildDetailRow(Icons.person, 'Tên', data['name'] ?? 'N/A'),
            _buildDetailRow(Icons.email, 'Email', data['email'] ?? 'N/A'),
            _buildDetailRow(Icons.phone, 'Số điện thoại', data['phone'] ?? 'N/A'),
            _buildDetailRow(Icons.security, 'Vai trò', data['role'] ?? 'user'),
            if (data['createdAt'] != null)
              _buildDetailRow(Icons.calendar_today, 'Ngày tạo', _formatDate(data['createdAt'])),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditDialog(user);
                    },
                    icon: Icon(Icons.edit),
                    label: Text('Chỉnh sửa'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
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
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.deepPurple, size: 20),
          ),
          SizedBox(width: 12),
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
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dialog chỉnh sửa
  void _showEditDialog(DocumentSnapshot user) {
    var data = user.data() as Map<String, dynamic>;
    String currentRole = data['role'] ?? 'user';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.edit, color: Colors.deepPurple),
            SizedBox(width: 8),
            Text('Chỉnh Sửa Vai Trò'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Radio<String>(
                value: 'user',
                groupValue: currentRole,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateUserRole(user.id, 'user');
                },
              ),
              title: Text('User'),
              subtitle: Text('Quyền người dùng thông thường'),
            ),
            ListTile(
              leading: Radio<String>(
                value: 'admin',
                groupValue: currentRole,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateUserRole(user.id, 'admin');
                },
              ),
              title: Text('Admin'),
              subtitle: Text('Quyền quản trị viên'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Hủy'),
          ),
        ],
      ),
    );
  }

  // Cập nhật vai trò
  void _updateUserRole(String userId, String newRole) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({'role': newRole});
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Cập nhật vai trò thành công'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 8),
              Text('Lỗi: ${e.toString()}'),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // Dialog lọc
  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.filter_alt, color: Colors.deepPurple),
            SizedBox(width: 8),
            Text('Lọc Theo Vai Trò'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildFilterOption('Tất cả'),
            _buildFilterOption('admin'),
            _buildFilterOption('user'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(String role) {
    return ListTile(
      leading: Radio<String>(
        value: role,
        groupValue: _filterRole,
        onChanged: (value) {
          setState(() {
            _filterRole = value!;
          });
          Navigator.pop(context);
        },
      ),
      title: Text(role == 'Tất cả' ? 'Tất cả' : role.capitalize()),
    );
  }

  // Format ngày tháng
  String _formatDate(Timestamp timestamp) {
    DateTime date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }
}

// Extension để capitalize string
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}