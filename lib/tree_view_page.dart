import 'package:flutter/material.dart';
// CHỈ import class Member và MemberManagerPage để tránh xung đột
import 'member_manager_page.dart' show Member, MemberManagerPage;

// --- Danh sách ảnh mặc định (Icons) ---
const String _maleDefaultAlive = 'ICON_MALE_ALIVE';
const String _femaleDefaultAlive = 'ICON_FEMALE_ALIVE';
const String _maleDefaultDeceased = 'ICON_MALE_DECEASED';
const String _femaleDefaultDeceased = 'ICON_FEMALE_DECEASED';
const String _noImagePlaceholder = '';

class TreeViewPage extends StatelessWidget {
  final List<Member> members;
  final VoidCallback onUpdated; // Dùng để gọi cập nhật UI sau khi quay lại (giữ lại nhưng không dùng)
  final bool isAdmin;

  const TreeViewPage({
    super.key,
    required this.members,
    required this.onUpdated,
    required this.isAdmin,
  });

  // Helper function để lấy widget ảnh/icon (cần thiết cho trang TreeView)
  Widget _getImageWidget(String url, {double size = 40.0, double iconSize = 24.0}) {
    // Hàm này phải được định nghĩa lại ở đây vì nó không thể được import từ _MemberManagerPageState
    switch (url) {
      case _maleDefaultAlive:
        return Icon(Icons.male, size: iconSize, color: Colors.blue.shade700);
      case _femaleDefaultAlive:
        return Icon(Icons.female, size: iconSize, color: Colors.pink.shade700);
      case _maleDefaultDeceased:
        return Icon(Icons.male, size: iconSize, color: Colors.red.shade700);
      case _femaleDefaultDeceased:
        return Icon(Icons.female, size: iconSize, color: Colors.red.shade700);
      case _noImagePlaceholder:
        return Icon(Icons.person_outline, size: iconSize, color: Colors.grey);
      default:
      // Kiểm tra URL hợp lệ để tránh lỗi
        final bool isValidUrl = Uri.tryParse(url)?.hasAbsolutePath == true;
        if (isValidUrl) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.network(
              url,
              height: size,
              width: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 24.0, color: Colors.red),
            ),
          );
        }
        return Icon(Icons.error_outline, size: iconSize, color: Colors.orange);
    }
  }

  // CẬP NHẬT: Hàm hiển thị chi tiết thành viên cho khách xem (HIỂN THỊ TOÀN BỘ)
  void _showMemberDetailsDialog(BuildContext context, Member member, List<Member> allMembers) {

    // Tạo danh sách widget cho Phu Thê
    List<Widget> spouseDetails = [];
    if (member.spouses.isEmpty) {
      spouseDetails.add(_buildDetailRow("Tình trạng Phu Thê:", "Độc thân"));
    } else {
      spouseDetails.add(const Padding(
        padding: EdgeInsets.only(top: 8.0, bottom: 4.0),
        child: Text("Danh sách Người Phối Ngẫu:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
      ));

      for (var spouse in member.spouses) {
        final order = spouse['order'] ?? '';
        final id = spouse['id'] ?? '';
        final status = spouse['status'] ?? 'Liên kết';
        final customName = spouse['customName'] ?? '';

        String detail;
        if (spouse['type'] == 'ID_INPUT' && id.isNotEmpty) {
          final spouseMember = allMembers.firstWhere(
                (m) => m.id == id,
            orElse: () => Member.empty(id: ''),
          );
          detail = spouseMember.name.isNotEmpty
              ? "${spouseMember.name} (ID: $id, $status)"
              : "ID: $id ($status - Tên không rõ)";
        } else if (spouse['type'] == 'CUSTOM_NAME' && customName.isNotEmpty) {
          detail = "$customName (Tự nhập, $status)";
        } else {
          // Xử lý các trường hợp Không rõ Sống/Mất
          detail = "Không rõ tên ($status)";
        }

        spouseDetails.add(_buildDetailRow(order, detail));
      }
    }

    // Chuỗi hiển thị Ngày sinh - Ngày mất
    String dateRange;
    if (member.lifeStatus == 'Đã mất') {
      dateRange = "Ngày sinh: ${member.birthDate} | Ngày mất: ${member.deathDate}";
    } else {
      dateRange = "Ngày sinh: ${member.birthDate} (Còn sống)";
    }

    // Tìm Cha/Mẹ
    final parent = allMembers.firstWhere(
          (m) => m.id == member.parentId,
      orElse: () => Member.empty(id: ''),
    );
    final parentName = parent.name.isNotEmpty ? "${parent.name} (ID: ${parent.id})" : "Không rõ/Thủy Tổ";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(20),
          title: Text(member.name, style: TextStyle(fontWeight: FontWeight.bold, color: member.lifeStatus == 'Đã mất' ? Colors.red : Colors.brown)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: Colors.brown.shade300, width: 2),
                    ),
                    child: Center(child: _getImageWidget(member.imageUrl, size: 100, iconSize: 48)),
                  ),
                ),
                const SizedBox(height: 15),

                // --- Thông tin chi tiết ---
                _buildDetailRow("ID thành viên:", member.id),
                _buildDetailRow("Danh xưng:", member.generationName),
                _buildDetailRow("Vị thứ con:", member.childOrder.isNotEmpty ? member.childOrder : 'Chưa rõ'),
                _buildDetailRow("Cha/Mẹ:", parentName),

                const Divider(),

                _buildDetailRow("Tình trạng:", member.lifeStatus),
                _buildDetailRow("Thời gian:", dateRange),

                const Divider(height: 20),
                ...spouseDetails, // THÊM DANH SÁCH PHU THÊ ĐỘNG

                const Divider(height: 20),

                // CẬP NHẬT: Hiển thị trường mới
                if (member.lifeStatus == 'Còn sống' && member.contactPhone.isNotEmpty)
                  _buildDetailRow("SĐT liên hệ:", member.contactPhone),
                if (member.lifeStatus == 'Còn sống' && member.currentAddress.isNotEmpty)
                  _buildDetailRow("Địa chỉ cư trú:", member.currentAddress),

                if (member.lifeStatus == 'Đã mất' && member.burialPlace.isNotEmpty)
                  _buildDetailRow("Nơi chôn cất:", member.burialPlace),

                if (member.notes.isNotEmpty) ...[
                  const Divider(height: 20),
                  Text("Tiểu sử/Ghi chú:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown.shade600)),
                  const SizedBox(height: 5),
                  Text(member.notes),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  // Hàm helper để xây dựng hàng chi tiết
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.black54))),
        ],
      ),
    );
  }


  // Hàm xử lý click: Admin -> Chỉnh sửa; Guest -> Xem chi tiết
  void _handleMemberTap(BuildContext context, Member member, List<Member> allMembers) async {
    if (isAdmin) {
      // Admin: Chuyển đến trang quản lý với ID để chỉnh sửa
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MemberManagerPage(
            members: allMembers,
            // CẬP NHẬT: Bỏ onUpdated, vì dữ liệu đã được xử lý bằng StreamBuilder
            onUpdated: onUpdated,
            isAdmin: true,
            memberIdToEdit: member.id, // Truyền ID cần chỉnh sửa
          ),
        ),
      );
    } else {
      // Khách: Chỉ xem thông tin chi tiết
      _showMemberDetailsDialog(context, member, allMembers);
    }
  }


  @override
  Widget build(BuildContext context) {
    // Tạo map để truy nhanh con của mỗi thành viên
    final Map<String, List<Member>> childrenMap = {};
    for (var m in members) {
      childrenMap.putIfAbsent(m.parentId, () => []);
      childrenMap[m.parentId]!.add(m);
    }

    // Sắp xếp con theo Vị thứ con (childOrder)
    for (var key in childrenMap.keys) {
      childrenMap[key]!.sort((a, b) {
        final orderA = int.tryParse(a.childOrder) ?? 999;
        final orderB = int.tryParse(b.childOrder) ?? 999;
        return orderA.compareTo(orderB);
      });
    }

    // Tìm các gốc (những người không có parent)
    final roots = members.where((m) => m.parentId.isEmpty).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cây Gia Phả'),
        // Thêm nút Home và Quản lý
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Về trang chính',
            onPressed: () {
              // Quay về trang đầu tiên (HomePage)
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          if (isAdmin) // Chỉ hiển thị nếu là Admin
            IconButton(
              icon: const Icon(Icons.manage_accounts_outlined),
              tooltip: 'Quản lý thành viên',
              onPressed: () {
                // Chuyển sang trang Quản lý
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
        ],
      ),
      body: SingleChildScrollView(
        // Scroll dọc
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal, // Scroll ngang nếu cây quá rộng
          child: Padding(
            padding: const EdgeInsets.all(20),
            // CẬP NHẬT: Center Column để Đời 1 nằm giữa
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center, // CĂN GIỮA
                // Hiển thị thông báo nếu chưa có thành viên
                children: roots.isEmpty
                    ? [
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text(
                        "Chưa có thành viên nào là gốc (không có cha/mẹ). \nVui lòng thêm thành viên qua mục Quản lý thành viên.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    ),
                  )
                ]
                    : roots
                    .map((root) => _buildNode(context, root, childrenMap, members))
                    .toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Hàm xây dựng Node hiển thị (cập nhật để hiển thị nhiều phu thê và màu nền)
  Widget _buildNode(BuildContext context, Member member, Map<String, List<Member>> map, List<Member> allMembers) {
    final children = map[member.id] ?? [];

    // Logic màu sắc tên
    final isDeceased = member.lifeStatus == 'Đã mất';
    final nameColor = isDeceased ? Colors.red.shade700 : Colors.blue.shade700;

    // CẬP NHẬT: Màu nền thẻ (Đỏ vừa cho mất, Xanh vừa cho sống)
    final cardColor = isDeceased ? Colors.red.shade200 : Colors.lightBlue.shade200;
    final borderColor = isDeceased ? Colors.red.shade700 : Colors.blue.shade700;

    // CẬP NHẬT: Chuẩn bị chuỗi hiển thị thông tin Vợ/Chồng (ĐÃ ĐƠN GIẢN HÓA)
    String spouseText;
    if (member.spouses.isEmpty) {
      spouseText = 'Độc thân';
    } else {
      // Chỉ lấy thứ tự Vợ 1, Vợ 2,... để hiển thị ngắn gọn
      final spouseOrders = member.spouses.map((s) {
        if (s['type'] == 'CUSTOM_NAME') {
          return '${s['order']}: ${s['customName']}';
        }
        return s['order'] ?? '';
      }).join(', ');
      spouseText = spouseOrders;
    }

    final childOrderText = member.childOrder.isNotEmpty ? ' | Con thứ: ${member.childOrder}' : '';
    final genLabel = member.generationName.split('(').first.trim();

    return Column(
      // CẬP NHẬT: Căn giữa nút cha (member)
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // THẺ THÀNH VIÊN (Bọc bằng GestureDetector)
        GestureDetector(
          onTap: () => _handleMemberTap(context, member, allMembers), // Xử lý click
          child: Container(
            // CẬP NHẬT: Giảm padding ngang trên điện thoại
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              // CẬP NHẬT: Màu nền thẻ
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isAdmin ? Colors.brown.shade700 : borderColor, // Nhấn mạnh thẻ nếu là Admin hoặc dùng màu phân biệt
                width: isAdmin ? 2.5 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isAdmin ? 0.3 : 0.15),
                  blurRadius: 4,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Hình ảnh đại diện
                Container(
                  width: 36, // Giảm kích thước ảnh
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white, // Nền icon màu trắng
                  ),
                  child: Center(child: _getImageWidget(member.imageUrl, size: 36, iconSize: 20)),
                ),
                const SizedBox(width: 8), // Giảm khoảng cách

                // 2. Tên và thông tin chính
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Họ và tên + Danh xưng
                    Row(
                      children: [
                        Text(
                          "$genLabel: ",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal, color: Colors.brown.shade800), // Đổi màu Danh xưng
                        ),
                        Text(
                          member.name,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: nameColor), // Giữ màu Đỏ/Xanh cho Tên
                        ),
                      ],
                    ),

                    // Thông tin phụ (Phu thê + Con thứ)
                    Text(
                        "Phu Thê: $spouseText$childOrderText",
                        style: TextStyle(
                          fontSize: 11, // Giảm size
                          color: Colors.black54, // Màu chữ phụ
                          fontStyle: FontStyle.italic,
                        )
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // VÙNG CON
        if (children.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.center, // CĂN GIỮA ĐƯỜNG NỐI
            children: [
              // Đường nối từ Cha/Mẹ xuống con
              Container(
                height: 10.0, // Giảm khoảng cách
                width: 2.0,
                color: Colors.brown.shade600, // Đổi màu đường nối
                margin: const EdgeInsets.only(top: 4.0),
              ),

              // Bọc Wrap bằng Container để định nghĩa đường ngang và căn giữa
              Container(
                // ĐƯỜNG NGANG
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.brown.shade600,
                      width: 2.0,
                    ),
                  ),
                ),
                padding: const EdgeInsets.only(top: 10.0),
                child: Wrap(
                  alignment: WrapAlignment.center, // CĂN GIỮA CÁC CON
                  spacing: 40.0, // Tăng khoảng cách giữa các con
                  runSpacing: 15.0,
                  children: children.map((c) {
                    return Padding(
                      // Tạo đường dọc nhỏ đi xuống từ đường ngang
                      padding: const EdgeInsets.only(top: 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            height: 10.0,
                            width: 2.0,
                            color: Colors.brown.shade600,
                          ),
                          // Đệ quy gọi con
                          _buildNode(context, c, map, allMembers),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
      ],
    );
  }
}