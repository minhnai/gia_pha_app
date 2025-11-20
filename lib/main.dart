import 'package:flutter/material.dart';
import 'dart:convert';

// CÁC IMPORT THƯ VIỆN HIVE ĐÃ BỊ XÓA ĐỂ TRÁNH LỖI TRONG MÔI TRƯỜNG HIỆN TẠI

// Chỉ import Member và MemberManagerPage từ đây
import 'member_manager_page.dart' show Member, MemberManagerPage;
// Chỉ import TreeViewPage và ClanInfoPage từ đây
import 'tree_view_page.dart' show TreeViewPage;
import 'clan_info_page.dart' show ClanInfoPage;

// --- MÔ PHỎ HÀM LƯU/TẢI DỮ LIỆU BỀN VỮNG (HIVE) ---
// *******************************************************************
// GIẢI PHÁP HIVE: SỬ DỤNG MAP TOÀN CỤC ĐỂ MÔ PHỎ HIVE BOX (Lưu trữ bền vững)
// *******************************************************************
// Map này đại diện cho dữ liệu trong Hive Box. Chúng ta vẫn dùng biến toàn cục
// vì không thể truy cập ổ đĩa trong môi trường này.
final Map<String, Member> _memberBox = {};
bool _isHiveInitialized = false;

// Hàm khởi tạo Hive (giả lập)
Future<void> _initHive() async {
  // Trong ứng dụng thật: await Hive.initFlutter();
  // Trong ứng dụng thật: _memberBox = await Hive.openBox<Member>('memberBox');
  await Future.delayed(const Duration(milliseconds: 50));
  _isHiveInitialized = true;
}

// Hàm tải dữ liệu từ Hive (giả lập)
Future<List<Member>> _loadMembers() async {
  if (!_isHiveInitialized) {
    await _initHive();
  }
  // Trong ứng dụng thật: return _memberBox.values.toList();
  // Ở đây, chúng ta sẽ tải dữ liệu từ bộ nhớ tạm để mô phỏng việc khôi phục
  // Nếu có dữ liệu trong _memberBox, ta dùng nó, không thì trả về rỗng.
  return _memberBox.values.toList();
}

// Hàm lưu (thêm hoặc cập nhật) thành viên vào Hive (giả lập)
Future<void> saveMemberToHive(Member member) async {
  if (!_isHiveInitialized) return;
  // Trong ứng dụng thật: await _memberBox.put(member.id, member);
  // Cập nhật Map cục bộ:
  _memberBox[member.id] = member;
  await Future.delayed(const Duration(milliseconds: 50));
}

// Hàm xóa thành viên khỏi Hive (giả lập)
Future<void> deleteMemberFromHive(String memberId) async {
  if (!_isHiveInitialized) return;
  // Trong ứng dụng thật: await _memberBox.delete(memberId);
  // Xóa khỏi Map cục bộ:
  _memberBox.remove(memberId);
  await Future.delayed(const Duration(milliseconds: 50));
}
// -------------------------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 1. Khởi tạo Hive
  await _initHive();
  // 2. Tải dữ liệu lần đầu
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
  bool _isLoadingInitial = true;
  // Thay thế _isFirebaseInitialized bằng _isHiveInitialized
  bool _isHiveReady = false;

  // THAY ĐỔI: Thêm một Key để cưỡng bức HomePage (và TreeViewPage) rebuild khi dữ liệu thay đổi.
  Key _homePageKey = UniqueKey();


  @override
  void initState() {
    super.initState();
    // 1. Kiểm tra Hive đã sẵn sàng chưa (Nó được gọi trong main.dart, nhưng ta kiểm tra lại)
    _checkHiveStatus();
  }

  Future<void> _checkHiveStatus() async {
    // Giả lập kiểm tra trạng thái Hive (đã được khởi tạo trong main)
    await Future.delayed(const Duration(milliseconds: 50));
    setState(() {
      _isHiveReady = _isHiveInitialized;
      _isLoadingInitial = false;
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

  // HÀM QUAN TRỌNG: Hàm cập nhật dữ liệu. Giờ nó chỉ đảm bảo buộc Widget rebuild.
  void _onMembersUpdated() {
    setState(() {
      // Buộc HomePage phải Rebuild và tải lại dữ liệu qua FutureBuilder
      _homePageKey = UniqueKey();
    });
  }


  @override
  Widget build(BuildContext context) {
    // HIỂN THỊ MÀN HÌNH CHỜ NẾU CHƯA KHỞI TẠO HIVE (MÔ PHỎ)
    if (!_isHiveReady) {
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
              const Text("Đang khởi tạo cơ sở dữ liệu (Giả lập Hive)...", style: TextStyle(color: Colors.black54)),
            ],
          )),
        ),
      );
    }

    // Nếu đã đăng nhập/chọn Khách, dùng FutureBuilder để lắng nghe dữ liệu mới nhất
    if (_isLoggedIn != null) {
      return FutureBuilder<List<Member>>(
        // LÚC NÀO CŨNG TẢI LẠI DỮ LIỆU TỪ HIVE (GIẢ LẬP)
        future: _loadMembers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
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

          if (snapshot.hasError) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Gia Phả Tộc Lê Văn - Chi Ba',
              theme: ThemeData(colorSchemeSeed: Colors.red, useMaterial3: true),
              home: Scaffold(
                body: Center(child: Text("LỖI: Không thể tải dữ liệu: ${snapshot.error}", style: TextStyle(color: Colors.red))),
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