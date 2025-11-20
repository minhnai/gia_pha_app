import 'package:flutter/material.dart';
// CẬP NHẬT: Import các trang cần điều hướng
import 'member_manager_page.dart' show Member, MemberManagerPage;
import 'tree_view_page.dart' show TreeViewPage;


class ClanInfoPage extends StatelessWidget {
  // CẬP NHẬT: Thêm members và onUpdated
  final List<Member> members;
  final VoidCallback onUpdated;
  final VoidCallback onLogout;
  final bool isAdmin;

  const ClanInfoPage({
    super.key,
    required this.members, // Thêm
    required this.onUpdated, // Thêm
    required this.onLogout,
    required this.isAdmin
  });

  // Thông tin cố định của tộc (Dữ liệu đã được cập nhật)
  static const String clanName = "Gia Phả Tộc Lê Văn - Chi Ba";
  static const String address = "Xã Phong Nam, Phường Hòa Xuân, Thành Phố Đà Nẵng";
  static const String currentHead = "Ông Lê Văn Thức (Đời 10)"; // Cập nhật Trưởng Tộc
  static const String historyContent = "Đang Cập Nhật..."; // Cập nhật Lịch sử
  static const String contactEmail = "minhnai@gmail.com"; // Cập nhật Email liên hệ
  static const String templeImage = "https://placehold.co/600x300/F4D3C0/333?text=Nhà+Thờ+Tộc+Lê+Văn+-+Đà+Nẵng"; // Ảnh nhà thờ tượng trưng

  // Danh sách ngày giỗ (Âm lịch)
  static const List<Map<String, String>> anniversaryDates = [
    {"day": "Mồng 7 tháng Giêng (ÂL)", "name": "Ngày Giỗ Tổ Chính"}, // Cập nhật ngày giỗ
    {"day": "Các ngày khác", "name": "Đang Cập Nhật"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Cập nhật tiêu đề AppBar theo yêu cầu
        title: const Text('Thông tin chung về Tộc Lê Văn - Chi Ba'),
        centerTitle: true,
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Về trang chính',
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: onLogout,
            tooltip: 'Đăng xuất',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. Hình ảnh Nhà thờ và Tiêu đề ---
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.network(
                templeImage,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 200,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 200,
                  color: Colors.brown.shade100,
                  child: const Center(child: Text("Hình ảnh Nhà thờ Tộc\n(Gia Phả Tộc Lê Văn - Chi Ba)", textAlign: TextAlign.center)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              clanName,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.brown.shade800),
            ),

            const Divider(height: 24),

            // --- 2. Trưởng Tộc và Địa chỉ ---
            _buildInfoSection(Icons.account_circle, "Trưởng Tộc hiện tại:", currentHead),
            _buildInfoSection(Icons.location_on, "Địa chỉ Nhà thờ Tộc:", address),

            const SizedBox(height: 24),

            // --- 3. Lịch sử Tộc ---
            Text(
              "Lịch sử Tộc Lê Văn - Chi Ba",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown.shade600),
            ),
            const SizedBox(height: 8),
            const Text(
              historyContent, // Nội dung "Đang Cập Nhật"
              style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),

            const SizedBox(height: 24),

            // --- 4. Danh sách Ngày Giỗ ---
            Text(
              "Danh sách các Ngày Giỗ Chính",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown.shade600),
            ),
            const SizedBox(height: 8),
            ...anniversaryDates.map((date) => Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: Icon(Icons.calendar_today, color: Colors.red.shade700),
                title: Text(date["name"]!, style: const TextStyle(fontWeight: FontWeight.w500)),
                subtitle: Text(date["day"]!, style: const TextStyle(color: Colors.red)),
                dense: true,
              ),
            )).toList(),

            const SizedBox(height: 30),

            // CẬP NHẬT: Thêm mục Điều hướng nhanh
            Text(
              "Điều hướng nhanh",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown.shade600),
            ),
            const SizedBox(height: 12),

            // Nút Xem Cây Gia Phả
            Card(
              elevation: 2,
              child: ListTile(
                leading: Icon(Icons.account_tree_outlined, color: Colors.brown.shade600),
                title: const Text("Xem Cây Gia Phả"),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TreeViewPage(
                        members: members,
                        onUpdated: onUpdated,
                        isAdmin: isAdmin,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Nút Quản lý Thành viên (Chỉ Admin)
            if (isAdmin)
              Card(
                elevation: 2,
                margin: const EdgeInsets.only(top: 8),
                child: ListTile(
                  leading: Icon(Icons.manage_accounts_outlined, color: Colors.brown.shade400),
                  title: const Text("Quản lý Thành viên"),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MemberManagerPage(
                          members: members,
                          onUpdated: onUpdated,
                          isAdmin: isAdmin,
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 30),

            // --- 5. Mục Góp ý và Liên hệ ---
            Text(
              "Góp ý và Liên hệ",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown.shade600),
            ),
            const SizedBox(height: 8),
            _buildInfoSection(Icons.mail, "Email Liên Hệ:", contactEmail),
            const TextField(
              maxLines: 5,
              decoration: InputDecoration(
                labelText: "Mời con cháu góp ý...",
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                // CẬP NHẬT: Thay đổi thông báo cho phù hợp với Firestore
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cảm ơn bạn đã gửi góp ý! (Nếu cần lưu trữ vĩnh viễn, cần dùng Firestore cho tính năng này)')),
                );
              },
              icon: const Icon(Icons.send),
              label: const Text("Gửi Góp ý"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 40),

            // --- 6. Bản Quyền và Phiên bản ---
            const Center(
              child: Column(
                children: [
                  Divider(height: 1, thickness: 1, color: Colors.brown),
                  SizedBox(height: 10),
                  Text(
                    "Bản Quyền thuộc Tộc Lê Văn - Chi Ba",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.brown),
                  ),
                  Text(
                    "Phiên bản V1.1-2025",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    "Người soạn Lee Nai (0914.609739 Nại)",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // Hàm xây dựng các mục thông tin
  Widget _buildInfoSection(IconData icon, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.brown, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                Text(
                  content,
                  style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}