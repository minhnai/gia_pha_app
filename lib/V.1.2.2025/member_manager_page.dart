import 'package:flutter/material.dart';
import 'tree_view_page.dart'; // Import TreeViewPage để dùng trong AppBar
import 'dart:convert'; // Dùng cho JSON (giữ lại cho Member.fromJson/toJson)
// import 'package:cloud_firestore/cloud_firestore.dart'; // ĐÃ XÓA DÒNG NÀY

// Import các hàm giả lập Firestore từ main.dart
import 'main.dart' show saveMemberToFirestore, deleteMemberFromFirestore;

// --- Cố định Danh sách Thế hệ ---
const List<String> GENERATION_NAMES = [
  'THỦY TỔ (Đời 1)',
  'TIÊN TỔ (Đời 2)',
  'VIỄN TỔ (Đời 3)',
  'CAO TỔ (Đời 4)',
  'TẰNG TỔ (Đời 5)',
  'KỴ / TẰNG KỴ (Đời 6)',
  'ÔNG TỔ (Đời 7)',
  'CỤ TỔ (Đời 8)',
  'ÔNG NỘI / ÔNG NGOẠI (Đời 9)',
  'CHA / MẸ (Đời 10)',
  'BẠN (Đời 11)',
  'CON (Đời 12)',
  'CHÁU (Đời 13)',
  'CHẮT (Đời 14)',
  'CHÍT (Đời 15)',
  'HUYỀN TÔN (Đời 16)',
  'CAO HUYỀN TÔN (Đời 17)',
];

// Cố định Danh sách Thứ tự Phu Thê
const List<String> SPOUSE_ORDER_OPTIONS = [
  'Độc thân',
  'Vợ 1', 'Vợ 2', 'Vợ 3', 'Vợ 4', 'Vợ 5',
  'Chồng 1', 'Chồng 2', 'Chồng 3', 'Chồng 4',
];

const List<String> CHILD_ORDER_OPTIONS = [
  '1', '2', '3', '4', '5', '6', '7', '8', '9', '10',
];

// --- Member Model (Không thay đổi) ---
class Member {
  String id;
  String name;
  String birthDate;
  String deathDate;
  String parentId;
  String imageUrl;
  String generationName;
  String lifeStatus;
  String notes;
  String childOrder;
  String currentAddress;
  String contactPhone;
  String burialPlace;
  List<Map<String, String>> spouses; // Danh sách nhiều người phối ngẫu

  Member({
    required this.id,
    required this.name,
    this.birthDate = '',
    this.deathDate = '',
    this.parentId = '',
    this.imageUrl = '',
    this.generationName = '',
    this.lifeStatus = 'Còn sống',
    this.notes = '',
    this.childOrder = '',
    this.currentAddress = '',
    this.contactPhone = '',
    this.burialPlace = '',
    this.spouses = const [],
  });

  Member.empty({required this.id})
      : name = '',
        birthDate = '',
        deathDate = '',
        parentId = '',
        imageUrl = '',
        generationName = '',
        lifeStatus = '',
        notes = '',
        childOrder = '',
        currentAddress = '',
        contactPhone = '',
        burialPlace = '',
        spouses = const [];

  // Thêm hàm JSON TO
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'birthDate': birthDate,
    'deathDate': deathDate,
    'parentId': parentId,
    'imageUrl': imageUrl,
    'generationName': generationName,
    'lifeStatus': lifeStatus,
    'notes': notes,
    'childOrder': childOrder,
    'currentAddress': currentAddress,
    'contactPhone': contactPhone,
    'burialPlace': burialPlace,
    'spouses': spouses, // List<Map<String, String>>
  };

  // Thêm hàm JSON FROM
  factory Member.fromJson(Map<String, dynamic> json) {
    // Xử lý List<dynamic> từ JSON thành List<Map<String, String>>
    List<Map<String, String>> loadedSpouses = [];
    if (json['spouses'] is List) {
      for (var item in json['spouses']) {
        if (item is Map) {
          loadedSpouses.add(Map<String, String>.from(item as Map<String, dynamic>));
        }
      }
    }

    return Member(
      id: json['id'] as String? ?? '', // Dùng ?? '' cho an toàn
      name: json['name'] as String? ?? '',
      birthDate: json['birthDate'] as String? ?? '',
      deathDate: json['deathDate'] as String? ?? '',
      parentId: json['parentId'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      generationName: json['generationName'] as String? ?? GENERATION_NAMES.first,
      lifeStatus: json['lifeStatus'] as String? ?? 'Còn sống',
      notes: json['notes'] as String? ?? '',
      childOrder: json['childOrder'] as String? ?? '',
      currentAddress: json['currentAddress'] as String? ?? '',
      contactPhone: json['contactPhone'] as String? ?? '',
      burialPlace: json['burialPlace'] as String? ?? '',
      spouses: loadedSpouses,
    );
  }
}
// --- Kết thúc Member Model ---

// Danh sách ảnh mặc định (dùng chung)
const String _maleDefaultAlive = 'ICON_MALE_ALIVE';
const String _femaleDefaultAlive = 'ICON_FEMALE_ALIVE';
const String _maleDefaultDeceased = 'ICON_MALE_DECEASED';
const String _femaleDefaultDeceased = 'ICON_FEMALE_DECEASED';
const String _noImagePlaceholder = '';

class MemberManagerPage extends StatefulWidget {
  final List<Member> members;
  final VoidCallback onUpdated;
  final bool isAdmin;
  final String? memberIdToEdit;

  const MemberManagerPage({
    super.key,
    required this.members,
    required this.onUpdated,
    this.isAdmin = true,
    this.memberIdToEdit,
  });

  @override
  State<MemberManagerPage> createState() => _MemberManagerPageState();
}

class _MemberManagerPageState extends State<MemberManagerPage> {
  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController burialController = TextEditingController();

  // State
  String? editingId;
  String lifeStatus = 'Còn sống';
  String _currentImageUrl = '';

  // Dropdown States
  late String _selectedGeneration; // Danh xưng (late vì phải khởi tạo trong initState)
  String? _selectedChildOrder; // Vị thứ con
  String? _selectedParentId; // ID Cha/Mẹ

  // Checkbox cho "Không rõ"
  bool isBirthDateUnknown = false;
  bool isDeathDateUnknown = false;

  // State quản lý ngày tháng đầy đủ
  DateTime? _birthDate;
  DateTime? _deathDate;

  // State quản lý nhiều người phối ngẫu
  List<Map<String, String>> _currentSpouses = [];

  // --- LOGIC TÍNH TOÁN THẾ HỆ ---
  int _getGenerationNumber(String generationName) {
    final index = GENERATION_NAMES.indexOf(generationName);
    return index != -1 ? index + 1 : 1; // Mặc định là đời 1 nếu không tìm thấy
  }

  // --- LOGIC GỢI Ý DANH XƯNG ---
  // Giữ lại hàm này
  String _calculateGenerationName(String parentId) {
    if (parentId.isEmpty) {
      return GENERATION_NAMES.first; // Thủy Tổ (Đời 1)
    }

    // Tìm cha/mẹ để lấy đời của họ
    final parent = widget.members.firstWhere(
          (m) => m.id == parentId,
      orElse: () => Member.empty(id: ''),
    );

    if (parent.generationName.isEmpty) return GENERATION_NAMES.first;

    final parentGenNum = _getGenerationNumber(parent.generationName);
    final nextGenNum = parentGenNum + 1;

    if (nextGenNum > 0 && nextGenNum <= GENERATION_NAMES.length) {
      return GENERATION_NAMES[nextGenNum - 1];
    }
    return GENERATION_NAMES.last; // Giá trị dự phòng
  }

  @override
  void initState() {
    super.initState();
    // Khởi tạo an toàn cho Dropdown Danh xưng
    _selectedGeneration = GENERATION_NAMES.first;

    if (widget.memberIdToEdit != null) {
      _loadMemberForEditing(widget.memberIdToEdit!);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    notesController.dispose();
    addressController.dispose();
    phoneController.dispose();
    burialController.dispose();
    super.dispose();
  }

  // Khôi phục ngày tháng từ chuỗi dd/MM/yyyy
  DateTime? _parseDate(String dateString) {
    if (dateString.isEmpty || dateString == 'Không rõ') return null;
    final parts = dateString.split('/');
    if (parts.length == 3) {
      try {
        return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  // Chuyển DateTime sang chuỗi dd/MM/yyyy (Xử lý thủ công, không dùng intl)
  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _getBirthDateString() {
    return isBirthDateUnknown ? 'Không rõ' : _formatDate(_birthDate);
  }

  String _getDeathDateString() {
    if (lifeStatus == 'Đã mất') {
      return isDeathDateUnknown ? 'Không rõ' : _formatDate(_deathDate);
    }
    return ''; // Nếu còn sống thì không có ngày mất
  }

  void _loadMemberForEditing(String id) {
    final memberToEdit = widget.members.firstWhere(
          (m) => m.id == id,
      orElse: () => Member.empty(id: ''),
    );

    if (memberToEdit.id.isNotEmpty) {
      editingId = memberToEdit.id;
      nameController.text = memberToEdit.name;

      // Khôi phục trạng thái Ngày tháng
      isBirthDateUnknown = memberToEdit.birthDate == 'Không rõ';
      isDeathDateUnknown = memberToEdit.deathDate == 'Không rõ';

      // Dropdown States
      _selectedParentId = memberToEdit.parentId.isNotEmpty ? memberToEdit.parentId : null;
      // Khôi phục ChildOrder an toàn
      _selectedChildOrder = CHILD_ORDER_OPTIONS.contains(memberToEdit.childOrder)
          ? memberToEdit.childOrder
          : null;

      // Cập nhật Danh xưng (đảm bảo giá trị cũ vẫn hợp lệ)
      _selectedGeneration = GENERATION_NAMES.contains(memberToEdit.generationName)
          ? memberToEdit.generationName
          : GENERATION_NAMES.first;

      _currentImageUrl = memberToEdit.imageUrl;
      notesController.text = memberToEdit.notes;
      addressController.text = memberToEdit.currentAddress;
      // SỬA LỖI CHÍNH TẢ: Thay 'memberToedit' bằng 'memberToEdit'
      phoneController.text = memberToEdit.contactPhone;
      burialController.text = memberToEdit.burialPlace;
      lifeStatus = memberToEdit.lifeStatus;

      // Khôi phục Ngày sinh/mất từ chuỗi (nếu không phải "Không rõ")
      _birthDate = _parseDate(memberToEdit.birthDate);
      _deathDate = _parseDate(memberToEdit.deathDate);

      // Khôi phục Danh sách Phu Thê
      _currentSpouses = List.from(memberToEdit.spouses);
    }
    setState(() {});
  }

  void _clearForm() {
    editingId = null;
    nameController.clear();
    notesController.clear();
    addressController.clear();
    phoneController.clear();
    burialController.clear();
    _currentImageUrl = '';

    _birthDate = null;
    _deathDate = null;
    isBirthDateUnknown = false;
    isDeathDateUnknown = false;
    lifeStatus = 'Còn sống';
    _selectedParentId = null;
    _selectedChildOrder = null;
    _selectedGeneration = GENERATION_NAMES.first;
    _currentSpouses = []; // Xóa danh sách phối ngẫu

    setState(() {});
  }

  Future<void> _saveMember() async {
    // 1. Kiểm tra validation cơ bản
    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập Họ tên.')));
      return;
    }
    if (isBirthDateUnknown == false && _getBirthDateString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn Ngày sinh hoặc chọn "Không rõ".')));
      return;
    }
    if (lifeStatus == 'Đã mất' && isDeathDateUnknown == false && _getDeathDateString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn Ngày mất hoặc chọn "Không rõ".')));
      return;
    }
    // Kiểm tra Vị thứ con nếu có cha/mẹ
    if (_selectedParentId != null && _selectedParentId!.isNotEmpty && _selectedChildOrder == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn Vị thứ con.')));
      return;
    }

    // 2. Xác định ID mới (nếu là thêm mới)
    // SỬA LỖI: Dùng DateTime.microsecondsSinceEpoch.toString() để giả lập tạo ID thay vì dùng FirebaseFirestore
    final String memberId = editingId ?? DateTime.now().microsecondsSinceEpoch.toString();

    // 3. Xác định URL ảnh
    String finalImageUrl = _currentImageUrl;
    if (_currentImageUrl.isEmpty) {
      // Dùng ID giả lập để tạo hash code
      final isMale = memberId.hashCode.isEven;
      if (lifeStatus == 'Còn sống') {
        finalImageUrl = isMale ? _maleDefaultAlive : _femaleDefaultAlive;
      } else {
        finalImageUrl = isMale ? _maleDefaultDeceased : _femaleDefaultDeceased;
      }
    }

    // 4. Tạo đối tượng Member mới
    final newMember = Member(
      id: memberId,
      name: nameController.text,
      birthDate: _getBirthDateString(),
      deathDate: _getDeathDateString(),
      parentId: _selectedParentId ?? '',
      imageUrl: finalImageUrl,
      generationName: _selectedGeneration,
      lifeStatus: lifeStatus,
      notes: notesController.text,
      childOrder: _selectedChildOrder ?? '',
      currentAddress: lifeStatus == 'Còn sống' ? addressController.text : '',
      contactPhone: lifeStatus == 'Còn sống' ? phoneController.text : '',
      burialPlace: lifeStatus == 'Đã mất' ? burialController.text : '',
      spouses: _currentSpouses,
    );

    // THAY ĐỔI LỖI 1: Cập nhật List cục bộ TẠI ĐÂY TRƯỚC KHI LƯU GIẢ LẬP
    if (editingId == null) {
      widget.members.add(newMember);
    } else {
      final index = widget.members.indexWhere((m) => m.id == editingId);
      if (index != -1) {
        widget.members[index] = newMember;
      }
    }

    // 5. Cập nhật lên Firestore (Giả lập)
    try {
      // Gọi hàm lưu giả lập, hàm này dùng list đã được widget.members cập nhật
      await saveMemberToFirestore(newMember);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${editingId == null ? "Thêm mới" : "Cập nhật"} thành viên thành công!')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi khi lưu dữ liệu: $e')));
      return;
    }

    // 6. Xóa form và cập nhật UI chính (Nếu là List cục bộ)
    _clearForm();
    setState(() {}); // Buộc màn hình quản lý cập nhật danh sách Listview
    widget.onUpdated(); // Bắt buộc phải gọi để HomePage tải lại dữ liệu cục bộ (Rebuild FutureBuilder)

    // Quay lại nếu đang ở chế độ chỉnh sửa từ TreeView
    if (widget.memberIdToEdit != null) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _deleteMember(String id) async {
    // Hiển thị hộp thoại xác nhận trước khi xóa
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa thành viên ${widget.members.firstWhere((m) => m.id == id).name}? (Dữ liệu sẽ mất vĩnh viễn)'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // THAY ĐỔI LỖI 1: Cập nhật List cục bộ TRƯỚC khi lưu giả lập
      widget.members.removeWhere((m) => m.id == id);

      try {
        await deleteMemberFromFirestore(id); // GỌI HÀM GIẢ LẬP
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa thành viên thành công!')));
        widget.onUpdated(); // Bắt buộc phải gọi để HomePage tải lại dữ liệu cục bộ
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi khi xóa dữ liệu: $e')));
      }

      // Xóa form và reset state
      _clearForm();
      setState(() {});
    }
  }

  // Helper function để lấy widget ảnh/icon (cần thiết cho form - Không thay đổi)
  Widget _getImageWidget(String url, {double size = 50.0, double iconSize = 24.0}) {
    // Logic của hàm này (không thay đổi)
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

  // --- LOGIC DATE PICKER (Không thay đổi) ---

  Future<void> _selectDate(BuildContext context, bool isBirthDate) async {
    final initialDate = DateTime.now();
    final firstDate = DateTime(1700);
    final lastDate = DateTime.now().add(const Duration(days: 365));

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isBirthDate
          ? (_birthDate ?? initialDate)
          : (_deathDate ?? initialDate),
      firstDate: firstDate,
      lastDate: lastDate,
      initialDatePickerMode: DatePickerMode.day, // Mặc định là chọn ngày, tháng, năm
    );

    if (selectedDate != null) {
      setState(() {
        if (isBirthDate) {
          _birthDate = selectedDate;
          isBirthDateUnknown = false;
        } else {
          _deathDate = selectedDate;
          isDeathDateUnknown = false;
        }
      });
    }
  }

  // --- LOGIC HỘP THOẠI ẢNH (Không thay đổi) ---
  Future<void> _showImagePickerDialog(BuildContext context) async {
    final TextEditingController urlController = TextEditingController();

    if (_currentImageUrl.isNotEmpty && !_currentImageUrl.startsWith('ICON_')) {
      urlController.text = _currentImageUrl;
    }

    String tempImageUrl = _currentImageUrl;

    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        final List<Map<String, String>> defaultImages = [
          {'label': 'Không ảnh', 'url': _noImagePlaceholder},
          {'label': 'Nam (Sống)', 'url': _maleDefaultAlive},
          {'label': 'Nữ (Sống)', 'url': _femaleDefaultAlive},
          {'label': 'Nam (Mất)', 'url': _maleDefaultDeceased},
          {'label': 'Nữ (Mất)', 'url': _femaleDefaultDeceased},
        ];

        return StatefulBuilder(
          builder: (context, setStateInDialog) {

            if (urlController.text.isNotEmpty && Uri.tryParse(urlController.text)?.hasAbsolutePath == true) {
              tempImageUrl = urlController.text;
            }

            return AlertDialog(
              title: const Text('Chọn Ảnh Đại Diện'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('1. Chọn từ thư viện ảnh mặc định:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: defaultImages.map((img) {
                        final isSelected = tempImageUrl == img['url'] && !urlController.text.isNotEmpty;
                        return GestureDetector(
                          onTap: () {
                            setStateInDialog(() {
                              tempImageUrl = img['url']!;
                              urlController.clear();
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected ? Colors.blue.shade700 : Colors.grey,
                                width: isSelected ? 3.0 : 1.0,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: _getImageWidget(img['url']!, size: 50, iconSize: 30),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 0.0, bottom: 4.0),
                                  child: Text(img['label']!, style: const TextStyle(fontSize: 10)),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const Divider(height: 20),

                    const Text('2. Hoặc dán URL hình ảnh bên ngoài:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: urlController,
                      decoration: const InputDecoration(
                        hintText: 'Dán URL ảnh...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      ),
                      onChanged: (value) {
                        setStateInDialog(() {
                          if (Uri.tryParse(value)?.hasAbsolutePath == true) {
                            tempImageUrl = value;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    if (tempImageUrl.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Xem trước:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 8),
                          _getImageWidget(tempImageUrl, size: 100, iconSize: 50),
                        ],
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(tempImageUrl);
                  },
                  child: const Text('Chọn'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        _currentImageUrl = result;
      });
    }
  }

  // --- LOGIC QUẢN LÝ NHIỀU PHU THÊ (Không thay đổi) ---

  void _addSpouse(String order, String type, String? id, String? customName) {
    if (order.isEmpty) return;
    setState(() {
      _currentSpouses.add({
        'order': order,
        'type': type,
        'id': id ?? '',
        'customName': customName ?? '', // Tên tùy chỉnh
        // Thêm status cho rõ ràng, mặc dù type đã ngụ ý
        'status': (type == 'UNKNOWN_DECEASED' ? 'Đã mất' : (type == 'UNKNOWN_ALIVE' ? 'Còn sống' : 'Liên kết')),
      });
    });
  }

  void _removeSpouse(int index) {
    setState(() {
      _currentSpouses.removeAt(index);
    });
  }

  // Hàm hiển thị hộp thoại thêm Phu Thê
  void _showAddSpouseDialog(BuildContext context) {
    String? selectedOrder;
    String? selectedType;
    final TextEditingController idController = TextEditingController();
    final TextEditingController customNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Thêm Người Phối Ngẫu Mới'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setStateInDialog) {
              // Các biến này phải được định nghĩa cục bộ trong StatefulBuilder
              final bool isIdRequired = selectedType == 'ID_INPUT';
              final bool isCustomNameRequired = selectedType == 'CUSTOM_NAME';

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. Thứ tự Vợ/Chồng
                  DropdownButtonFormField<String>(
                    value: selectedOrder,
                    decoration: const InputDecoration(
                      labelText: "Thứ tự (Vợ 1, Chồng 2...)",
                      border: OutlineInputBorder(),
                    ),
                    items: SPOUSE_ORDER_OPTIONS.map((order) => DropdownMenuItem(
                      value: order,
                      child: Text(order),
                    )).toList(),
                    onChanged: (String? newValue) {
                      setStateInDialog(() {
                        selectedOrder = newValue;
                        selectedType = null; // Reset loại liên kết khi đổi thứ tự
                        idController.clear();
                        customNameController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  // 2. Loại liên kết
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(
                      labelText: "Liên kết với thành viên",
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'ID_INPUT', child: Text('Liên kết ID thành viên')),
                      DropdownMenuItem(value: 'CUSTOM_NAME', child: Text('Tự nhập Tên (Không có ID)')), // Tùy chọn mới
                      DropdownMenuItem(value: 'UNKNOWN_DECEASED', child: Text('Không rõ tên (Đã mất)')),
                      DropdownMenuItem(value: 'UNKNOWN_ALIVE', child: Text('Không rõ tên (Còn sống)')),
                    ],
                    onChanged: (String? newValue) {
                      setStateInDialog(() {
                        selectedType = newValue;
                        idController.clear();
                        customNameController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  // 3. Nhập ID (Chỉ khi cần)
                  if (isIdRequired)
                    TextField(
                      controller: idController,
                      decoration: const InputDecoration(
                        labelText: "ID thành viên phối ngẫu",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  // 4. Nhập Tên Tùy chỉnh (Chỉ khi cần)
                  if (isCustomNameRequired)
                    TextField(
                      controller: customNameController,
                      decoration: const InputDecoration(
                        labelText: "Tên người phối ngẫu",
                        border: OutlineInputBorder(),
                      ),
                    ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedOrder != null && selectedType != null) {
                  // PHẦN CHỈNH SỬA: Tính toán lại cờ ngay tại đây
                  final bool isIdRequired = selectedType == 'ID_INPUT';
                  final bool isCustomNameRequired = selectedType == 'CUSTOM_NAME';

                  // Kiểm tra ID nếu bắt buộc
                  if (isIdRequired && idController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Vui lòng nhập ID thành viên để liên kết.')),
                    );
                    return;
                  }
                  // Kiểm tra Tên tùy chỉnh nếu bắt buộc
                  if (isCustomNameRequired && customNameController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Vui lòng nhập Tên người phối ngẫu.')),
                    );
                    return;
                  }

                  // Lấy giá trị từ controller TÙY THUỘC vào loại đã chọn
                  final id = isIdRequired ? idController.text : null;
                  final customName = isCustomNameRequired ? customNameController.text : null;

                  _addSpouse(selectedOrder!, selectedType!, id, customName);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vui lòng chọn Thứ tự và Loại liên kết.')),
                  );
                }
              },
              child: const Text('Thêm'),
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    // --- Lọc danh sách Cha/Mẹ hợp lệ (Thế hệ liền trước) ---
    final int currentGenNum = _getGenerationNumber(_selectedGeneration);
    final int requiredParentGenNum = currentGenNum - 1;

    List<Member> potentialParents = widget.members.where((m) {
      if (editingId != null && m.id == editingId) return false; // Không thể chọn chính mình
      final parentGenNum = _getGenerationNumber(m.generationName);
      return parentGenNum == requiredParentGenNum;
    }).toList();


    return Scaffold(
      appBar: AppBar(
        title: Text(editingId == null ? "Thêm Thành Viên Mới" : "Chỉnh Sửa Thành Viên"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Cập nhật: Gọi onUpdated khi thoát để Home Page cập nhật lại list
            widget.onUpdated();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Về trang chính',
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_tree_outlined),
            tooltip: 'Xem Cây Gia Phả',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TreeViewPage(
                    members: widget.members,
                    onUpdated: widget.onUpdated,
                    isAdmin: widget.isAdmin,
                  ),
                ),
              );
            },
          )
        ],
      ),
      body: Column(children: [
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  editingId == null ? "Thêm Thành viên Mới" : "Chỉnh sửa Thành viên (ID: ${editingId!})",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(),

                // 1. CHỌN HÌNH ẢNH
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showImagePickerDialog(context),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('1. Chọn/Chèn Ảnh Đại Diện'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          side: const BorderSide(color: Colors.brown),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_currentImageUrl.isNotEmpty)
                      Container(
                        height: 54,
                        width: 54,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(color: Colors.grey.shade300)
                        ),
                        child: Center(child: _getImageWidget(_currentImageUrl, size: 54, iconSize: 24)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),


                // 2. Họ và tên
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "2. Họ tên (*)", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),

                // 3. Danh xưng Thế hệ
                DropdownButtonFormField<String>(
                  value: _selectedGeneration,
                  decoration: const InputDecoration(
                    labelText: "3. Danh xưng Thế hệ (*)",
                    border: OutlineInputBorder(),
                  ),
                  items: GENERATION_NAMES.map((name) => DropdownMenuItem(
                    value: name,
                    child: Text(name),
                  )).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedGeneration = newValue!;
                      // Khi đổi danh xưng, reset Cha/Mẹ
                      _selectedParentId = null;
                      _selectedChildOrder = null;
                    });
                  },
                ),
                const SizedBox(height: 12),


                // 4. Tình trạng sống/chết (Radio Buttons)
                Row(
                  children: [
                    const Text("4. Tình trạng:", style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Còn sống'),
                        value: 'Còn sống',
                        groupValue: lifeStatus,
                        onChanged: (value) {
                          setState(() {
                            lifeStatus = value!;
                            isDeathDateUnknown = false;
                            _deathDate = null;
                          });
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Đã mất'),
                        value: 'Đã mất',
                        groupValue: lifeStatus,
                        onChanged: (value) {
                          setState(() {
                            lifeStatus = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 5. Ngày sinh (CÓ CHECKBOX KHÔNG RÕ)
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: isBirthDateUnknown ? null : () => _selectDate(context, true),
                        child: AbsorbPointer(
                          absorbing: true,
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: "5. Ngày sinh (*): ${_getBirthDateString()}",
                              border: const OutlineInputBorder(),
                              suffixIcon: const Icon(Icons.calendar_today),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 120,
                      child: Row(
                        children: [
                          Checkbox(
                            value: isBirthDateUnknown,
                            onChanged: (bool? value) {
                              setState(() {
                                isBirthDateUnknown = value!;
                                if (isBirthDateUnknown) {
                                  _birthDate = null;
                                }
                              });
                            },
                          ),
                          const Text("Không rõ"),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 6. Ngày mất & Nơi chôn cất (Chỉ hiển thị khi Đã mất)
                if (lifeStatus == 'Đã mất') ...[
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: isDeathDateUnknown ? null : () => _selectDate(context, false),
                          child: AbsorbPointer(
                            absorbing: true,
                            child: TextField(
                              decoration: InputDecoration(
                                labelText: "6. Ngày mất (*): ${_getDeathDateString()}",
                                border: const OutlineInputBorder(),
                                suffixIcon: const Icon(Icons.calendar_today),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 120,
                        child: Row(
                          children: [
                            Checkbox(
                              value: isDeathDateUnknown,
                              onChanged: (bool? value) {
                                setState(() {
                                  isDeathDateUnknown = value!;
                                  if (isDeathDateUnknown) {
                                    _deathDate = null;
                                  }
                                });
                              },
                            ),
                            const Text("Không rõ"),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: burialController, decoration: const InputDecoration(labelText: "6a. Nơi chôn cất mộ phần", border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                ],

                // 7. Thông tin liên hệ (Chỉ hiển thị khi Còn sống)
                if (lifeStatus == 'Còn sống') ...[
                  TextField(controller: addressController, decoration: const InputDecoration(labelText: "7. Địa chỉ cư trú hiện tại", border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: "7a. Số điện thoại liên hệ", border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                ],

                const Divider(height: 24),
                const Text("8. Liên kết Gia Phả", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
                const SizedBox(height: 12),

                // 8a. DROPDOOWN ID Cha/Mẹ
                DropdownButtonFormField<String>(
                  value: _selectedParentId,
                  decoration: const InputDecoration(
                    labelText: "8a. ID Cha/Mẹ (Chọn người đời trước)",
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text("Chọn ID Cha/Mẹ..."),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Không có (Thủy Tổ)')),
                    ...potentialParents.map((member) => DropdownMenuItem(
                      value: member.id,
                      child: Text("${member.name} (${member.generationName} | ID: ${member.id})"),
                    )).toList(),
                  ],
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedParentId = newValue;
                    });
                  },
                ),
                const SizedBox(height: 12),

                // 8b. Vị thứ con
                DropdownButtonFormField<String>(
                  value: _selectedChildOrder,
                  decoration: InputDecoration(
                    labelText: "8b. Vị thứ con (1, 2, 3...)${_selectedParentId != null && _selectedParentId!.isNotEmpty ? ' (*)' : ''}", // Cập nhật điều kiện
                    border: const OutlineInputBorder(),
                  ),
                  items: CHILD_ORDER_OPTIONS.map((order) => DropdownMenuItem(
                    value: order,
                    child: Text(order),
                  )).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedChildOrder = newValue;
                    });
                  },
                ),
                const SizedBox(height: 12),

                // 8c. QUẢN LÝ NHIỀU PHU THÊ
                const Divider(height: 24),
                const Text("8c. Người Phối Ngẫu (Phu Thê)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
                const SizedBox(height: 12),

                // Danh sách Phu Thê hiện tại
                ..._currentSpouses.asMap().entries.map((entry) {
                  final index = entry.key;
                  final spouse = entry.value;
                  String info = spouse['order']!;

                  if (spouse['type'] == 'ID_INPUT') {
                    info += ' (ID: ${spouse['id']})';
                  } else if (spouse['type'] == 'CUSTOM_NAME') {
                    info += ' (Tên: ${spouse['customName']})';
                  } else if (spouse['type'] == 'UNKNOWN_DECEASED') {
                    info += ' (Không rõ - Đã mất)';
                  } else if (spouse['type'] == 'UNKNOWN_ALIVE') {
                    info += ' (Không rõ - Còn sống)';
                  }

                  return Card(
                    color: Colors.brown.shade50,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      title: Text(info, style: const TextStyle(fontSize: 14)),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => _removeSpouse(index),
                      ),
                    ),
                  );
                }).toList(),

                // Nút Thêm Phu Thê
                OutlinedButton.icon(
                  onPressed: () => _showAddSpouseDialog(context),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Thêm Người Phối Ngẫu'),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.brown.shade300),
                  ),
                ),
                const SizedBox(height: 20),

                // 9. Ghi chú
                TextField(controller: notesController, maxLines: 3, decoration: const InputDecoration(labelText: "9. Ghi chú / Tiểu sử", border: OutlineInputBorder())),
                const SizedBox(height: 20),

                // Nút Thao tác
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _clearForm,
                      child: const Text("Xóa Form"),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: _saveMember,
                      icon: Icon(editingId == null ? Icons.add : Icons.update),
                      label: Text(editingId == null ? "Thêm Thành Viên" : "Cập Nhật"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: editingId == null ? Colors.blue.shade700 : Colors.green.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const Divider(height: 1),

        // --- Danh sách thành viên (Phần hiển thị/Quản lý) ---
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text("Danh sách Thành Viên (${widget.members.length})", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          flex: 2,
          child: ListView.builder(
            itemCount: widget.members.length,
            itemBuilder: (context, index) {
              final member = widget.members[index];
              final isDeceased = member.lifeStatus == 'Đã mất';
              final nameColor = isDeceased ? Colors.red.shade700 : Colors.blue.shade800;

              // Hiển thị tóm tắt Phu Thê
              String spouseInfo;
              if (member.spouses.isEmpty) {
                spouseInfo = 'Độc thân';
              } else if (member.spouses.length == 1) {
                final spouse = member.spouses.first;
                if (spouse['type'] == 'CUSTOM_NAME') {
                  spouseInfo = '${spouse['order']}: ${spouse['customName']}';
                } else if (spouse['type'] == 'ID_INPUT') {
                  spouseInfo = '${spouse['order']}: ID ${spouse['id']}';
                } else {
                  spouseInfo = spouse['order']!;
                }
              } else {
                spouseInfo = 'Nhiều người phối ngẫu (${member.spouses.length})';
              }

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: SizedBox(
                    width: 40,
                    height: 40,
                    child: _getImageWidget(member.imageUrl, size: 40, iconSize: 24),
                  ),
                  title: Text(member.name, style: TextStyle(fontWeight: FontWeight.bold, color: nameColor)),
                  subtitle: Text("${member.generationName} | Sinh: ${member.birthDate} | Con thứ: ${member.childOrder} | Phu Thê: $spouseInfo"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Nút xem Ghi chú
                      if (member.notes.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.info_outline, color: Colors.indigo),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text("Tiểu sử/Ghi chú của ${member.name}"),
                                content: SingleChildScrollView(child: Text(member.notes)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Đóng"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.green),
                        tooltip: 'Chỉnh sửa',
                        onPressed: () => _loadMemberForEditing(member.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Xóa',
                        onPressed: () async { // ĐỔI THÀNH ASYNC
                          await _deleteMember(member.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        )
      ]),
    );
  }
}