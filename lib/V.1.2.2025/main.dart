import 'package:flutter/material.dart';
import 'dart:convert';

// CÁC IMPORT THƯ VIỆN FIRESTORE ĐÃ BỊ XÓA ĐỂ TRÁNH LỖI TRONG MÔI TRƯỜNG HIỆN TẠI

// Chỉ import Member và MemberManagerPage từ đây
import 'member_manager_page.dart' show Member, MemberManagerPage;
// Chỉ import TreeViewPage và ClanInfoPage từ đây
import 'tree_view_page.dart' show TreeViewPage;
import 'clan_info_page.dart' show ClanInfoPage;

// --- MÔ PHỎ HÀM LƯU/TẢI DỮ LIỆU CỤC BỘ (JSON) ĐỂ ỨNG DỤNG BIÊN DỊCH ---
// *******************************************************************
// GIẢI PHÁP TẠM THỜI: Dùng lại logic lưu cục bộ của phiên bản đầu.
// *******************************************************************
// Dùng biến toàn cục để lưu trữ dữ liệu (GIẢ LẬP FIRESTORE)
String _storageJson = '[]';
final Map<String, Member> _localMembersMap = {}; // Dùng Map để giả lập Firestore docs

void _syncMembersFromStorage() {
  try {
    final List<dynamic> jsonList = jsonDecode(_storageJson);
    _localMembersMap.clear();
    for (var json in jsonList) {
      final member = Member.fromJson(json);
      _localMembersMap[member.id] = member;
    }
  } catch (e) {
    // Nếu lỗi, vẫn để map rỗng
  }
}

Future<List<Member>> _loadMembers() async {
  _syncMembersFromStorage();
  // THAY ĐỔI: Thêm một độ trễ nhỏ để mô phỏng tải từ ổ đĩa
  await Future.delayed(const Duration(milliseconds: 50));
  return _localMembersMap.values.toList();
}

Future<void> _saveMembers(List<Member> members) async {
  final List<Map<String, dynamic>> jsonList = members.map((member) => member.toJson()).toList();
  _storageJson = jsonEncode(jsonList);
  // Cập nhật map sau khi lưu
  _syncMembersFromStorage();
}

// -------------------------------------------------------------------
// CÁC HÀM DỊCH VỤ FIRESTORE ĐÃ ĐƯỢC GIẢ LẬP ĐỂ KHÔNG GÂY LỖI:
// -------------------------------------------------------------------
// Hàm lưu (thêm hoặc cập nhật) thành viên (Giả lập)
Future<void> saveMemberToFirestore(Member member) async {
  _localMembersMap[member.id] = member;
  await _saveMembers(_localMembersMap.values.toList());
}

// Hàm xóa thành viên (Giả lập)
Future<void> deleteMemberFromFirestore(String memberId) async {
  _localMembersMap.remove(memberId);
  await _saveMembers(_localMembersMap.values.toList());
}
// -------------------------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Khởi tạo dữ liệu cục bộ trước khi chạy ứng dụng
  await _loadMembers();
  runApp(const GiaPhaApp());
}


// --- MÀN HÌNH ĐĂNG NHẬP (Dùng cho quyền Quản trị - Không đổi) ---
class LoginPage extends StatefulWidget {
  final ValueChanged<bool> onLogin;
  const LoginPage({super.key, required this.onLogin});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController(text: 'admin');
  final TextEditingController passwordController = TextEditingController();
  String _errorMessage = '';

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    const String adminUsername = 'admin';
    const String adminPassword = 'Abcd1234@';

    if (usernameController.text == adminUsername && passwordController.text == adminPassword) {
      widget.onLogin(true); // Đăng nhập thành công (Admin)
    } else if (usernameController.text == 'guest' || passwordController.text == 'guest') {
      widget.onLogin(false); // Đăng nhập với quyền Khách
    } else {
      setState(() {
        _errorMessage = 'Sai tên đăng nhập hoặc mật khẩu.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final formattedDate = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} - ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- Logo/Header mới ---
              const Icon(
                Icons.fireplace, // Icon Lư Hương tượng trưng
                size: 80,
                color: Colors.brown,
              ),
              const SizedBox(height: 10),
              const Text(
                'GIA PHẢ TỘC LÊ VĂN - CHI BA', // TIÊU ĐỀ LỚN
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.brown),
              ),
              const SizedBox(height: 8),
              Text(
                'Ngày: $formattedDate', // Ngày giờ hiện tại
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 20),

              // Giới hạn chiều rộng của Card trên màn hình lớn
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Truy cập Gia Phả Lê Văn - Chi Ba',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),

                        TextField(
                          controller: usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Tên đăng nhập (admin/guest)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.person),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Mật Khẩu',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.lock),
                          ),
                        ),
                        const SizedBox(height: 15),

                        if (_errorMessage.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(_errorMessage, style: const TextStyle(color: Colors.red)),
                          ),

                        ElevatedButton(
                          onPressed: _handleLogin,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: Colors.brown.shade600,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Đăng nhập'),
                        ),
                        const SizedBox(height: 10),

                        // Nút Khách xem
                        TextButton(
                          onPressed: () => widget.onLogin(false),
                          child: Text('Chỉ Xem (Khách)', style: TextStyle(color: Colors.brown.shade400)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- APP CHÍNH (Quản lý trạng thái đăng nhập và dữ liệu) ---
class GiaPhaApp extends StatefulWidget {
  const GiaPhaApp({super.key});

  @override
  State<GiaPhaApp> createState() => _GiaPhaAppState();
}

class _GiaPhaAppState extends State<GiaPhaApp> {
  // THAY ĐỔI: Members không còn là List<Member> trực tiếp, mà sẽ dùng FutureBuilder
  // để đảm bảo nó luôn tải dữ liệu mới nhất.
  bool? _isLoggedIn;
  bool _isLoadingInitial = true; // Cho lần tải đầu tiên
  bool _isFirebaseInitialized = false;

  // THAY ĐỔI: Thêm một Key để cưỡng bức HomePage (và TreeViewPage) rebuild khi dữ liệu thay đổi.
  Key _homePageKey = UniqueKey();


  @override
  void initState() {
    super.initState();
    // 1. Giả lập khởi tạo Firebase
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _isFirebaseInitialized = true;
      _isLoadingInitial = false; // Bỏ isLoadingInitial ở đây, sẽ dùng FutureBuilder
    });
  }

  void _updateLoginStatus(bool isAdmin) {
    setState(() {
      _isLoggedIn = isAdmin;
      // Reset Key để buộc HomePage tải lại dữ liệu khi đăng nhập
      _homePageKey = UniqueKey();
    });
  }

  void _logout() {
    setState(() {
      _isLoggedIn = null;
    });
  }

  // THAY ĐỔI: Hàm cập nhật dữ liệu. Giờ nó chỉ đảm bảo lưu và buộc Widget rebuild.
  void _onMembersUpdated() {
    // 1. Lưu dữ liệu mới nhất (đã được cập nhật trong List của MemberManagerPage)
    // THAY ĐỔI: Cần truyền List members mới nhất vào hàm _saveMembers.
    // Do List members của HomePage không được quản lý state trong _GiaPhaAppState,
    // ta cần buộc nó được tải lại trong FutureBuilder.

    setState(() {
      // Buộc HomePage phải Rebuild và tải lại dữ liệu qua FutureBuilder
      _homePageKey = UniqueKey();
    });
  }


  @override
  Widget build(BuildContext context) {
    // HIỂN THỊ MÀN HÌNH CHỜ NẾU CHƯA KHỞI TẠO FIREBASE (MÔ PHỎ)
    if (!_isFirebaseInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Gia Phả Tộc Lê Văn - Chi Ba',
        theme: ThemeData(
          colorSchemeSeed: Colors.brown,
          useMaterial3: true,
        ),
        home: Scaffold(
          body: Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.brown.shade600)),
              const SizedBox(height: 16),
              const Text("Đang khởi tạo dịch vụ (Giả lập Firebase)...", style: TextStyle(color: Colors.black54)),
            ],
          )),
        ),
      );
    }

    // Nếu đã đăng nhập/chọn Khách, dùng FutureBuilder để lắng nghe dữ liệu mới nhất
    if (_isLoggedIn != null) {
      return FutureBuilder<List<Member>>(
        // LÚC NÀO CŨNG TẢI LẠI DỮ LIỆU TỪ BỘ NHỚ CỤC BỘ GIẢ LẬP
        future: _loadMembers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting || !snapshot.hasData) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Gia Phả Tộc Lê Văn - Chi Ba',
              theme: ThemeData(colorSchemeSeed: Colors.brown, useMaterial3: true),
              home: Scaffold(
                body: Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.brown.shade600)),
                    const SizedBox(height: 16),
                    const Text("Đang tải dữ liệu gia phả...", style: TextStyle(color: Colors.black54)),
                  ],
                )),
              ),
            );
          }

          final members = snapshot.data ?? [];

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Gia Phả Tộc Lê Văn - Chi Ba',
            theme: ThemeData(
              colorSchemeSeed: Colors.brown,
              useMaterial3: true,
            ),
            home: HomePage(
              key: _homePageKey, // Dùng Key để buộc rebuild
              members: members,
              onMembersUpdated: _onMembersUpdated,
              isAdmin: _isLoggedIn!,
              onLogout: _logout,
            ),
          );
        },
      );
    }

    // Màn hình đăng nhập
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gia Phả Tộc Lê Văn - Chi Ba',
      theme: ThemeData(
        colorSchemeSeed: Colors.brown,
        useMaterial3: true,
      ),
      home: LoginPage(onLogin: _updateLoginStatus),
    );
  }
}

// --- HOMEPAGE (Điều hướng chính - Không đổi) ---
class HomePage extends StatelessWidget {
  final List<Member> members;
  final VoidCallback onMembersUpdated;
  final bool isAdmin;
  final VoidCallback onLogout;

  const HomePage({
    super.key,
    required this.members,
    required this.onMembersUpdated,
    required this.isAdmin,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    // Sử dụng LayoutBuilder để giới hạn chiều rộng trên máy tính bảng
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxButtonWidth = constraints.maxWidth > 600 ? 350 : constraints.maxWidth * 0.8;

        return Scaffold(
          appBar: AppBar(
            title: Text(isAdmin ? 'Gia Phả (Admin)' : 'Gia Phả (Khách xem)'),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: onLogout,
                tooltip: 'Đăng xuất',
              ),
            ],
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.family_restroom, size: 100, color: Colors.brown),
                const SizedBox(height: 20),

                // Nút Thông tin chung
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxButtonWidth),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ClanInfoPage(
                              members: members,
                              onUpdated: onMembersUpdated,
                              isAdmin: isAdmin,
                              onLogout: onLogout
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.brown.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("Thông tin chung về Tộc", style: TextStyle(fontSize: 16)),
                  ),
                ),

                const SizedBox(height: 15),

                // Nút quản lý thành viên (Chỉ Admin mới thấy)
                if (isAdmin)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxButtonWidth),
                    child: ElevatedButton(
                      onPressed: () async {
                        // CHỈNH SỬA: Bỏ gọi onMembersUpdated() sau khi quay lại
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MemberManagerPage(
                              members: members,
                              onUpdated: onMembersUpdated,
                              isAdmin: true,
                            ),
                          ),
                        );
                        // Khi quay lại, HomePage đã tự rebuild do onMembersUpdated() được gọi
                        // bên trong MemberManagerPage sau khi lưu thành công.
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.brown.shade400,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("Quản lý thành viên", style: TextStyle(fontSize: 16)),
                    ),
                  ),

                if (isAdmin) const SizedBox(height: 15),

                // Nút xem cây gia phả
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxButtonWidth),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TreeViewPage(
                            members: members,
                            onUpdated: onMembersUpdated,
                            isAdmin: isAdmin,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.brown.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("Xem cây gia phả", style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}