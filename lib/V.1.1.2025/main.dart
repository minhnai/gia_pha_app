import 'package:flutter/material.dart';
import 'dart:convert'; // Dùng cho JSON

// Chỉ import Member và MemberManagerPage từ đây
import 'member_manager_page.dart' show Member, MemberManagerPage;
// Chỉ import TreeViewPage và ClanInfoPage từ đây
import 'tree_view_page.dart' show TreeViewPage;
import 'clan_info_page.dart' show ClanInfoPage;

void main() {
  runApp(const GiaPhaApp());
}

// --- MÔ PHỎ HÀM LƯU/TẢI DỮ LIỆU CỤC BỘ (JSON) ---
// Giả định đây là nơi SharedPreferences lưu chuỗi JSON
String _storageJson = '[]';

Future<List<Member>> _loadMembers() async {
  try {
    // Giả lập độ trễ tải dữ liệu
    await Future.delayed(const Duration(milliseconds: 50));
    final List<dynamic> jsonList = jsonDecode(_storageJson);
    return jsonList.map((json) => Member.fromJson(json)).toList();
  } catch (e) {
    // print('Error loading members: $e');
    return [];
  }
}

Future<void> _saveMembers(List<Member> members) async {
  final List<Map<String, dynamic>> jsonList = members.map((member) => member.toJson()).toList();
  // Giả lập lưu vào bộ nhớ cục bộ
  _storageJson = jsonEncode(jsonList);
  // print('Saved JSON: $_storageJson');
}

// --- MÀN HÌNH ĐĂNG NHẬP (Dùng cho quyền Quản trị) ---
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
  List<Member> members = [];
  bool? _isLoggedIn; // null: chưa đăng nhập, true: admin, false: guest
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    final loadedMembers = await _loadMembers();
    setState(() {
      members = loadedMembers;
      _isLoading = false;
    });
  }

  void _updateLoginStatus(bool isAdmin) {
    setState(() {
      _isLoggedIn = isAdmin;
    });
  }

  void _logout() {
    setState(() {
      _isLoggedIn = null;
    });
  }

  void _onMembersUpdated() {
    setState(() {
      _saveMembers(members); // Lưu dữ liệu sau mỗi lần cập nhật
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget homeScreen;

    if (_isLoading) {
      homeScreen = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (_isLoggedIn == null) {
      homeScreen = LoginPage(onLogin: _updateLoginStatus);
    } else {
      homeScreen = HomePage(
        members: members,
        onMembersUpdated: _onMembersUpdated,
        isAdmin: _isLoggedIn!,
        onLogout: _logout,
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gia Phả Tộc Lê Văn - Chi Ba',
      theme: ThemeData(
        colorSchemeSeed: Colors.brown,
        useMaterial3: true,
      ),
      home: homeScreen,
    );
  }
}

// --- HOMEPAGE (Điều hướng chính) ---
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