# 📱 GIẢI THÍCH CHI TIẾT FLUTTER FRONTEND - CRUD MOBILE APP

> **Dành cho người mới bắt đầu - Không cần kinh nghiệm Dart trước đây**

## Mục Lục
1. [Flutter Là Gì?](#flutter-là-gì)
2. [Cấu Trúc Thư Mục](#cấu-trúc-thư-mục)
3. [main.dart - Điểm Vào](#maindart---điểm-vào-của-ứng-dụng)
4. [Widgets - Các Khối UI](#widgets---các-khối-ui)
5. [Models - Cấu Trúc Dữ Liệu](#models---cấu-trúc-dữ-liệu)
6. [Services - Kết Nối Backend](#services---kết-nối-backend)
7. [Screens - Các Màn Hình](#screens---các-màn-hình)
8. [State Management](#state-management)
9. [Ví Dụ Chi Tiết - Login Screen](#ví-dụ-chi-tiết---login-screen)

---

## Flutter Là Gì?

### Định Nghĩa
**Flutter** là framework để xây dựng ứng dụng mobile/web từ Google.

- **Cross-Platform** = 1 codebase chạy trên iOS, Android, Web
- **Ngôn Ngữ: Dart** = Ngôn ngữ lập trình được tạo bởi Google
- **Reactive** = UI tự động update khi dữ liệu thay đổi
- **Fast** = Hot reload (thay đổi code thấy ngay kết quả)

### So Sánh Với Các Framework Khác

| Framework | Ngôn Ngữ | Platform | Phức Tạp |
|-----------|----------|----------|----------|
| Flutter | Dart | iOS, Android, Web | Vừa phải |
| React Native | JavaScript | iOS, Android | Vừa phải |
| Native Android | Kotlin | Android | Phức tạp |
| Native iOS | Swift | iOS | Phức tạp |

---

## Cấu Trúc Thư Mục

```
flutter_app/
├── lib/                      # Code chính
│   ├── main.dart            # Điểm vào ứng dụng
│   ├── models/              # Cấu trúc dữ liệu
│   │   └── user.dart
│   ├── services/            # Kết nối backend
│   │   ├── api_service.dart
│   │   └── secure_storage_service.dart
│   ├── screens/             # Các màn hình
│   │   ├── login_screen.dart
│   │   ├── home_screen.dart
│   │   ├── products_list_screen.dart
│   │   └── ... (các screen khác)
│   ├── theme/               # Thiết kế giao diện
│   │   └── app_theme.dart
│   └── utils/               # Hàm tiện ích
│       ├── constants.dart
│       └── helpers.dart
├── assets/                  # Ảnh, font, tài nguyên
│   └── images/
├── pubspec.yaml             # Dependencies
└── test/                    # Unit tests
```

---

## main.dart - Điểm Vào Của Ứng Dụng

### Khái Niệm: Void Main()

```dart
void main() {
  runApp(const MyApp());
}
```

**Giải Thích:**
- `void` = Hàm không trả về giá trị gì
- `main()` = Hàm chính, chương trình bắt đầu từ đây
- `runApp(MyApp())` = Khởi động ứng dụng Flutter

**Analogous To:**
- **Backend**: `app.listen(PORT)` trong Node.js
- **Python**: `if __name__ == "__main__":`

### MyApp Widget

```dart
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/add-edit-user': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return AddEditUserScreen(userId: args);
        },
        // ... other routes
      },
    );
  }
}
```

#### Giải Thích Từng Phần

**`MaterialApp`** = Ứng dụng chính
- `title` = Tên ứng dụng
- `theme` = Giao diện (màu sắc, font, chủ đề)
- `home` = Màn hình hiển thị khi app khởi động (SplashScreen)
- `routes` = Bản đồ các màn hình (navigation)

**`routes` - Bản Đồ Điều Hướng:**

Giống như API routes ở backend:
```javascript
// Backend
app.get('/home', (req, res) => { ... });
app.get('/login', (req, res) => { ... });

// Frontend
'/home': (context) => const HomeScreen(),
'/login': (context) => const LoginScreen(),
```

**Ví Dụ: Route Với Tham Số**

```dart
'/add-edit-user': (context) {
  // Lấy tham số từ URL
  final args = ModalRoute.of(context)?.settings.arguments as String?;
  // Truyền tham số vào Widget
  return AddEditUserScreen(userId: args);
},
```

Khi gọi navigation:
```dart
Navigator.pushNamed(
  context,
  '/add-edit-user',
  arguments: 'user-id-123'  // Truyền dữ liệu
);
```

---

## Widgets - Các Khối UI

### Widgets Là Gì?

**Widget** = Khối UI (giao diện) trong Flutter

- **Mọi thứ là Widget** = Button, Text, Image, etc.
- **Nested** = Widget chứa Widget khác (giống HTML)
- **Immutable** = Không thay đổi (reactive)

### Widget vs HTML

```dart
// Flutter
Column(
  children: [
    Text('Hello'),
    ElevatedButton(
      onPressed: () {},
      child: Text('Click'),
    ),
  ],
)
```

```html
<!-- HTML -->
<div>
  <p>Hello</p>
  <button>Click</button>
</div>
```

### Các Widget Thường Dùng

| Widget | Ý Nghĩa | Ví Dụ |
|--------|---------|-------|
| `Text` | Hiển thị text | `Text('Hello')` |
| `Button` | Nút bấm | `ElevatedButton()` |
| `TextField` | Ô input | `TextField()` |
| `Column` | Xếp dọc | `Column(children: [...])` |
| `Row` | Xếp ngang | `Row(children: [...])` |
| `Container` | Hộp chứa | `Container(color: red)` |
| `Image` | Hình ảnh | `Image.network(url)` |
| `ListView` | Danh sách cuộn | `ListView.builder()` |
| `Scaffold` | Cấu trúc trang | `Scaffold(appBar, body)` |

### Ví Dụ: Column Widget

```dart
Column(
  children: [
    Text('Name'),           // Widget 1
    TextField(),            // Widget 2
    SizedBox(height: 16),   // Khoảng cách
    Text('Email'),          // Widget 3
    TextField(),            // Widget 4
  ],
)
```

**Output:**
```
Name
[________input field_____]

Email
[________input field_____]
```

### Ví Dụ: Row Widget

```dart
Row(
  children: [
    Icon(Icons.people),     // Widget 1
    SizedBox(width: 8),     // Khoảng cách
    Text('User'),           // Widget 2
  ],
)
```

**Output:** `[👤] User`

---

## Models - Cấu Trúc Dữ Liệu

### User Model

```dart
class User {
  final String id;
  final String username;
  final String email;
  final String? image;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.image,
    required this.createdAt,
    required this.updatedAt,
  });
```

**Giải Thích:**
- `final` = Không thể thay đổi (immutable)
- `required` = Bắt buộc phải có
- `?` = Có thể null (optional)

**Ví Dụ Tạo User:**

```dart
// Đúng - Bắt buộc có id, username, email
var user = User(
  id: '123',
  username: 'john',
  email: 'john@example.com',
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

// Sai - Thiếu id
var user = User(
  username: 'john',
  email: 'john@example.com',
);  // ❌ Error
```

### Factory Constructor - Chuyển JSON Thành Object

```dart
factory User.fromJson(Map<String, dynamic> json) {
  return User(
    id: json['_id'] ?? '',
    username: json['username'] ?? '',
    email: json['email'] ?? '',
    image: json['image'],
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
    updatedAt: json['updatedAt'] != null
        ? DateTime.parse(json['updatedAt'])
        : DateTime.now(),
  );
}
```

**Ý Nghĩa:**
- Backend gửi JSON: `{ "_id": "123", "username": "john", ... }`
- `fromJson()` chuyển JSON thành User object
- `??` = Operator "nếu null thì dùng giá trị mặc định"

**Ví Dụ:**

```dart
// JSON từ backend
final jsonData = {
  '_id': '507f1f77bcf86cd799439011',
  'username': 'john',
  'email': 'john@example.com',
  'createdAt': '2025-10-29T10:30:00Z',
};

// Chuyển JSON → User object
final user = User.fromJson(jsonData);
print(user.username);  // Output: john
```

### toJson() - Chuyển Object Thành JSON

```dart
Map<String, dynamic> toJson() {
  return {
    '_id': id,
    'username': username,
    'email': email,
    'image': image,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
```

**Ý Nghĩa:** Khi gửi User lên backend, chuyển object thành JSON

---

## Services - Kết Nối Backend

### API Service - Layer Giao Tiếp

```dart
class ApiService {
  static final String baseUrl = AppConstants.apiBaseUrl;
  
  // Kết nối tới backend
  // http://127.0.0.1:3000/api
}
```

### HTTP Requests

#### 1. POST - Gửi Dữ Liệu (Login)

```dart
static Future<Map<String, dynamic>> login({
  required String email,
  required String password,
}) async {
  try {
    // Tạo request
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    // Kiểm tra response
    if (response.statusCode == 200) {
      return {'success': true, 'data': jsonDecode(response.body)};
    } else {
      final error = jsonDecode(response.body);
      return {'success': false, 'error': error['error'] ?? 'Login failed'};
    }
  } catch (e) {
    return {'success': false, 'error': 'Connection error: $e'};
  }
}
```

**Giải Thích:**

1. **Tạo URL:**
```dart
Uri.parse('$baseUrl/auth/login')
// http://127.0.0.1:3000/api/auth/login
```

2. **Gửi JSON:**
```dart
body: jsonEncode({'email': email, 'password': password})
// {"email": "john@example.com", "password": "123456"}
```

3. **Nhận Response:**
```dart
if (response.statusCode == 200) {
  // Thành công - Parse JSON trả về
  jsonDecode(response.body)
} else {
  // Thất bại
}
```

4. **Xử Lý Lỗi:**
```dart
catch (e) {
  // Lỗi kết nối
}
```

**Flutter gọi login:**

```dart
final result = await ApiService.login(
  email: 'john@example.com',
  password: '123456',
);

if (result['success']) {
  print('Login successful');
  print(result['data']);  // { token, user }
} else {
  print('Error: ${result['error']}');
}
```

#### 2. GET - Lấy Dữ Liệu

```dart
static Future<Map<String, dynamic>> getUsers() async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      // Chuyển JSON array → List<User>
      final users = data.map((json) => User.fromJson(json)).toList();
      return {'success': true, 'data': users};
    } else {
      return {'success': false, 'error': 'Failed to load users'};
    }
  } catch (e) {
    return {'success': false, 'error': 'Connection error: $e'};
  }
}
```

**Giải Thích:**
- `http.get()` = GET request (không gửi body)
- `jsonDecode()` = Parse JSON string thành object
- `.map()` = Chuyển mỗi item trong array

**Ví Dụ:**

```dart
// Backend trả về:
[
  { "_id": "1", "username": "john", ... },
  { "_id": "2", "username": "jane", ... }
]

// Flutter xử lý:
final data = jsonDecode(response.body);  // Parse JSON
final users = data.map((json) => User.fromJson(json)).toList();
// users = [User(...), User(...)]
```

#### 3. PUT - Cập Nhật Dữ Liệu

```dart
static Future<Map<String, dynamic>> updateUser({
  required String id,
  String? username,
  String? email,
  String? password,
  File? imageFile,
}) async {
  try {
    var request = http.MultipartRequest(
      'PUT',
      Uri.parse('$baseUrl/users/$id')
    );

    // Thêm fields
    if (username != null) request.fields['username'] = username;
    if (email != null) request.fields['email'] = email;
    if (password != null) request.fields['password'] = password;

    // Thêm file ảnh
    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );
    }

    final response = await request.send();
    // ... xử lý response
  } catch (e) {
    return {'success': false, 'error': 'Connection error: $e'};
  }
}
```

**Giải Thích:**
- `MultipartRequest` = Request với file + fields
- `request.fields` = Form fields
- `request.files` = File upload

#### 4. DELETE - Xóa Dữ Liệu

```dart
static Future<Map<String, dynamic>> deleteUser(String id) async {
  try {
    final response = await http.delete(
      Uri.parse('$baseUrl/users/$id'),
    );

    if (response.statusCode == 200) {
      return {'success': true};
    } else {
      return {'success': false, 'error': 'Failed to delete'};
    }
  } catch (e) {
    return {'success': false, 'error': 'Connection error: $e'};
  }
}
```

---

### Secure Storage Service - Lưu Trữ An Toàn

```dart
class SecureStorageService {
  static const String _tokenKey = 'jwt_token';
  static const String _emailKey = 'user_email';

  static Future<void> saveToken(String token) async {
    // Lưu JWT token vào secure storage
  }

  static Future<String?> getToken() async {
    // Lấy JWT token
  }

  static Future<void> clearAll() async {
    // Xóa toàn bộ dữ liệu
  }
}
```

**Ý Nghĩa:**
- Lưu token ở nơi an toàn (mã hóa)
- Khi app restart, vẫn còn token
- Không lưu ở `SharedPreferences` (unsafe)

**Luồng Hoạt Động:**

```
1. User login
   ↓
2. Backend gửi JWT token
   ↓
3. Flutter lưu token bằng SecureStorageService
   ↓
4. App restart
   ↓
5. Flutter lấy token từ secure storage
   ↓
6. Gửi token lên server khi request
   ↓
7. Server verify token → Cho phép access
```

---

## Screens - Các Màn Hình

### Khái Niệm: StatefulWidget vs StatelessWidget

#### StatelessWidget - Không Có State

```dart
class MyWidget extends StatelessWidget {
  const MyWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text('Hello');
  }
}
```

**Đặc Điểm:**
- Không thay đổi sau khi build
- Hiệu suất tốt (không consume RAM)
- Ví dụ: Splash screen, detail screen tĩnh

#### StatefulWidget - Có State

```dart
class MyWidget extends StatefulWidget {
  const MyWidget({Key? key}) : super(key: key);

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Counter: $_counter'),
        ElevatedButton(
          onPressed: () {
            setState(() {
              _counter++;  // Cập nhật state
            });
          },
          child: Text('Increment'),
        ),
      ],
    );
  }
}
```

**Đặc Điểm:**
- Có state (dữ liệu có thể thay đổi)
- Gọi `setState()` khi cần update UI
- Ví dụ: Form, Login screen

**Sự Khác Biệt:**

| Aspect | StatelessWidget | StatefulWidget |
|--------|-----------------|-----------------|
| State | Không | Có |
| Build | Một lần | Mỗi khi setState() |
| Sử Dụng | Tĩnh | Động |
| RAM | Ít | Nhiều hơn |

---

### Login Screen - Ví Dụ Chi Tiết

```dart
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 1. Khai báo biến
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;

  // 2. Cleanup
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 3. Xử lý login
  Future<void> _login() async {
    // Validate
    if (_emailController.text.isEmpty || 
        _passwordController.text.isEmpty) {
      SnackBarHelper.showError(context, 'Email and password required');
      return;
    }

    // Bắt đầu loading
    setState(() => _isLoading = true);

    // Gọi API
    final result = await ApiService.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    // Kết thúc loading
    setState(() => _isLoading = false);

    if (result['success']) {
      // Lấy token từ response
      final token = result['data']['token'];
      final email = result['data']['user']['email'];

      // Lưu token
      await SecureStorageService.saveToken(token);
      await SecureStorageService.saveEmail(email);

      if (mounted) {
        SnackBarHelper.showSuccess(context, 'Login successful');
        // Chuyển trang tới Home
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } else {
      SnackBarHelper.showError(context, result['error']);
    }
  }

  // 4. Build UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF6200EA), Color(0xFF3700B3)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo + Title
              Icon(Icons.people_alt, size: 64, color: Colors.white),
              const SizedBox(height: 16),
              const Text(
                'CRUD Mobile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),

              // Email Input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Password Input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TextField(
                  controller: _passwordController,
                  obscureText: !_showPassword,  // Ẩn password
                  decoration: InputDecoration(
                    hintText: 'Password',
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(_showPassword
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Login Button
              SizedBox(
                width: 200,
                height: 50,
                child: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: _login,
                        child: const Text('Login'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

#### Giải Thích Từng Phần

**1. TextEditingController - Kiểm Soát Input**

```dart
final _emailController = TextEditingController();

// Lấy giá trị
String email = _emailController.text;

// Đặt giá trị
_emailController.text = 'john@example.com';

// Xóa
_emailController.clear();
```

**2. setState() - Update UI**

```dart
setState(() {
  _isLoading = true;  // Thay đổi biến
});
// UI tự động rebuild với biến mới
```

**3. TextField - Ô Input**

```dart
TextField(
  controller: _emailController,
  keyboardType: TextInputType.emailAddress,  // Keyboard kiểu email
  decoration: InputDecoration(
    hintText: 'Email',
    prefixIcon: Icon(Icons.email),
    suffixIcon: Icon(Icons.clear),
  ),
)
```

**4. Navigator - Chuyển Trang**

```dart
// Đơn giản
Navigator.pushNamed(context, '/home');

// Xóa màn hình trước (không thể back)
Navigator.pushReplacementNamed(context, '/home');

// Pop (quay lại)
Navigator.pop(context);
```

**5. SnackBar - Thông Báo**

```dart
SnackBar(
  content: Text('Login successful'),
  duration: Duration(seconds: 2),
);

// Helper
SnackBarHelper.showSuccess(context, 'Login successful');
SnackBarHelper.showError(context, 'Error: Invalid credentials');
```

---

### Home Screen - Danh Sách Users

```dart
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<User>> _usersFuture;
  User? _currentUser;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadCurrentUser();
  }

  void _loadUsers() {
    setState(() {
      _usersFuture = _fetchUsers();
    });
  }

  Future<List<User>> _fetchUsers() async {
    final result = await ApiService.getUsers();
    if (result['success']) {
      return result['data'];
    } else {
      throw Exception(result['error']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: FutureBuilder<List<User>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          // 1. Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Error
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // 3. Empty
          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('No users'));
          }

          // 4. Success - Hiển thị danh sách
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: user.image != null
                        ? NetworkImage(
                            AppConstants.buildImageUrl(user.image))
                        : null,
                    child: user.image == null
                        ? Icon(Icons.person)
                        : null,
                  ),
                  title: Text(user.username),
                  subtitle: Text(user.email),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Text('Edit'),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/add-edit-user',
                            arguments: user.id,
                          );
                        },
                      ),
                      PopupMenuItem(
                        child: Text('Delete'),
                        onTap: () => _deleteUser(user.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        onPressed: () {
          Navigator.pushNamed(context, '/add-edit-user');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

#### FutureBuilder - Xử Lý Async Data

```dart
FutureBuilder<List<User>>(
  future: _usersFuture,  // Future (async operation)
  builder: (context, snapshot) {
    // snapshot.connectionState = trạng thái của future
    if (snapshot.connectionState == ConnectionState.waiting) {
      return CircularProgressIndicator();  // Loading
    }

    if (snapshot.hasError) {
      return Text('Error: ${snapshot.error}');  // Error
    }

    final users = snapshot.data ?? [];  // Dữ liệu
    return ListView(...);  // Success
  },
)
```

**Quy Trình:**
1. Gọi API (`_usersFuture`)
2. Đang chờ → Hiển thị loading spinner
3. API trả về → Hiển thị danh sách
4. API lỗi → Hiển thị error message

---

## State Management

### Khái Niệm

**State** = Dữ liệu có thể thay đổi của UI

```dart
class Counter extends StatefulWidget {
  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int _count = 0;  // ← State

  void _increment() {
    setState(() {
      _count++;  // Thay đổi state
    });
    // UI rebuild tự động
  }
}
```

### setState() - Cập Nhật UI

```dart
setState(() {
  // Thay đổi biến
  _isLoading = true;
  _userName = 'john';
  _items.add('new item');
});
// Flutter tự động rebuild widget
```

**Thứ Tự Thực Hiện:**
1. Thay đổi state
2. `setState()` gọi `build()` lại
3. UI update

---

## Ví Dụ Chi Tiết - Login Screen

### Quy Trình Login

```
1. User nhập email + password
   ↓
2. Bấm "Login" button
   ↓
3. _login() được gọi
   ↓
4. Validate input
   ├─ Nếu rỗng → Hiển thị error
   └─ Nếu OK → Tiếp
   ↓
5. Hiển thị loading spinner (setState)
   ↓
6. Gọi ApiService.login()
   ↓
7. Backend xử lý, trả về response
   ↓
8. Ẩn loading spinner (setState)
   ↓
9. Kiểm tra response
   ├─ Nếu lỗi → Hiển thị error message
   └─ Nếu thành công → Lưu token + Chuyển trang
   ↓
10. Navigator.pushReplacementNamed('/home')
```

### Code Chi Tiết

```dart
Future<void> _login() async {
  // 1. Validate
  if (_emailController.text.isEmpty || 
      _passwordController.text.isEmpty) {
    SnackBarHelper.showError(context, 'Email and password required');
    return;
  }

  // 2. Loading
  setState(() => _isLoading = true);

  // 3. Gọi API
  final result = await ApiService.login(
    email: _emailController.text,
    password: _passwordController.text,
  );

  // 4. Kết thúc loading
  setState(() => _isLoading = false);

  // 5. Xử lý kết quả
  if (result['success']) {
    // Thành công
    final token = result['data']['token'];
    final email = result['data']['user']['email'];

    // Lưu token
    await SecureStorageService.saveToken(token);
    await SecureStorageService.saveEmail(email);

    // Chuyển trang
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  } else {
    // Thất bại
    SnackBarHelper.showError(context, result['error']);
  }
}
```

---

## Theme - Thiết Kế Giao Diện

### AppTheme

```dart
class AppTheme {
  // Màu sắc
  static const Color primaryColor = Color(0xFF6200EA);
  static const Color accentColor = Color(0xFF03DAC6);
  static const Color errorColor = Color(0xFFCF6679);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,  // Material Design 3
      primaryColor: primaryColor,
      // Cấu hình AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      // Cấu hình Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
      // Cấu hình TextField
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
```

**Lợi Ích:**
- Thiết kế nhất quán trên toàn app
- Dễ thay đổi theme (dark/light)
- Tái sử dụng code

---

## Constants - Hằng Số

```dart
class AppConstants {
  static const String apiBaseUrl = 'http://127.0.0.1:3000/api';
  static const String serverBaseUrl = 'http://127.0.0.1:3000';

  static String buildImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    return '$serverBaseUrl$imagePath';
  }
}
```

**Ý Nghĩa:**
- Tập trung quản lý URL, hằng số
- Dễ thay đổi (ví dụ: đổi domain)
- Tránh hardcode giá trị

**Sử Dụng:**
```dart
// Ảnh từ backend
final imageUrl = AppConstants.buildImageUrl('/uploads/avatar.jpg');
// http://127.0.0.1:3000/uploads/avatar.jpg
```

---

## Helpers - Hàm Tiện Ích

```dart
class SnackBarHelper {
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
```

**Lợi Ích:**
- Tái sử dụng code
- Nhất quán UI
- Dễ bảo trì

**Sử Dụng:**
```dart
SnackBarHelper.showSuccess(context, 'Login successful');
SnackBarHelper.showError(context, 'Invalid email');
```

---

## Dart Basics - Ngôn Ngữ Lập Trình

### Biến & Kiểu Dữ Liệu

```dart
// Kiểu tường minh
String name = 'John';
int age = 25;
double height = 1.75;
bool isActive = true;
List<String> emails = ['john@example.com'];
Map<String, dynamic> userData = {'name': 'john', 'age': 25};

// Kiểu hàm ý
var name = 'John';  // Dart tự biết là String
final email = 'john@example.com';  // Không thể thay đổi
const maxRetries = 3;  // Hằng số compile-time
```

### Nullable vs Non-nullable

```dart
// Non-nullable (không thể null)
String name = 'John';
// name = null;  // ❌ Error

// Nullable (có thể null)
String? email = null;
email = 'john@example.com';  // ✓ OK
```

### Operators

```dart
// Null coalescing (nếu null thì dùng giá trị mặc định)
String? name;
String displayName = name ?? 'Guest';

// Null-safe
String? email;
int length = email?.length ?? 0;
```

### Loop & Iteration

```dart
// For loop
for (int i = 0; i < 10; i++) {
  print(i);
}

// For-in loop
List<String> names = ['john', 'jane'];
for (String name in names) {
  print(name);
}

// Map
List<int> numbers = [1, 2, 3];
List<int> doubled = numbers.map((n) => n * 2).toList();
// [2, 4, 6]
```

### Functions

```dart
// Hàm thông thường
void greet(String name) {
  print('Hello, $name');
}

// Hàm trả về giá trị
int add(int a, int b) {
  return a + b;
}

// Arrow function
int multiply(int a, int b) => a * b;

// Optional parameters
void configure({String? api, int? timeout}) {
  print('API: ${api ?? 'default'}');
}
configure(api: 'http://api.example.com', timeout: 30);
```

### Async/Await

```dart
// Future (giống Promise trong JavaScript)
Future<String> fetchData() {
  return Future.delayed(Duration(seconds: 2), () => 'Data');
}

// Async function
Future<void> main() async {
  // Chờ result
  String result = await fetchData();
  print(result);  // Data
}

// Try-catch
try {
  String result = await fetchData();
} catch (e) {
  print('Error: $e');
}
```

---

## Kết Luận

### Quy Trình Hoàn Chỉnh

```
1. main.dart khởi động app
   ↓
2. Hiển thị SplashScreen
   ↓
3. Chuyển trang tới LoginScreen
   ↓
4. User nhập credentials + bấm Login
   ↓
5. ApiService gọi backend (/auth/login)
   ↓
6. Backend xác thực + trả về token
   ↓
7. Flutter lưu token bằng SecureStorageService
   ↓
8. Chuyển trang tới HomeScreen
   ↓
9. HomeScreen gọi ApiService.getUsers()
   ↓
10. Backend trả về danh sách users
   ↓
11. FutureBuilder parse dữ liệu
   ↓
12. UI rebuild với danh sách users
```

### Kiến Trúc Ứng Dụng

```
main.dart (Điểm vào)
   ↓
screens/ (UI Layers)
   ├─ LoginScreen (Đăng nhập)
   ├─ SignUpScreen (Đăng ký) ← NEW
   ├─ HomeScreen (Trang chính)
   ├─ ProductsListScreen (Danh sách sản phẩm)
   ├─ AddEditProductScreen (Tạo/Chỉnh sửa sản phẩm)
   └─ ... (các màn hình khác)
   ↓
services/ (Logic Layer)
   ├─ ApiService (Gọi backend)
   └─ SecureStorageService (Lưu token)
   ↓
models/ (Data Layer)
   └─ User, Product (Cấu trúc dữ liệu)
   ↓
theme/ + utils/ (Config Layer)
   ├─ AppTheme (Thiết kế)
   ├─ Constants (Hằng số)
   └─ Helpers (Hàm tiện ích)
```

---

## Tính Năng Mới - Sign Up Screen

### Khái Niệm

**Sign Up Screen** cho phép người dùng tạo tài khoản mới mà không cần admin can thiệp. Trước đây người dùng phải được admin tạo thủ công từ HomeScreen, giờ đây họ có thể tự đăng ký.

### Quy Trình Đăng Ký

```
1. Người dùng nhập: username, email, password, confirm password
   ↓
2. Validation (kiểm tra lỗi)
   - Username không trống
   - Email hợp lệ (có @)
   - Password ≥ 6 ký tự
   - Confirm Password = Password
   ↓
3. Gọi ApiService.createUser()
   ↓
4. Backend kiểm tra email có trùng không
   ↓
5. Nếu thành công: Thông báo + quay lại LoginScreen
   Nếu lỗi: Hiển thị lỗi
```

### Code Example - SignUpScreen

```dart
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    // 1. Validation
    if (_usernameController.text.isEmpty) {
      SnackBarHelper.showError(context, 'Username is required');
      return;
    }
    if (_emailController.text.isEmpty) {
      SnackBarHelper.showError(context, 'Email is required');
      return;
    }
    if (!_emailController.text.contains('@')) {
      SnackBarHelper.showError(context, 'Invalid email format');
      return;
    }
    if (_passwordController.text.length < 6) {
      SnackBarHelper.showError(context, 'Password must be at least 6 characters');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      SnackBarHelper.showError(context, 'Passwords do not match');
      return;
    }

    // 2. Gọi API
    setState(() => _isLoading = true);
    final result = await ApiService.createUser(
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    setState(() => _isLoading = false);

    if (result['success']) {
      if (mounted) {
        SnackBarHelper.showSuccess(context, 'Account created! Please login');
        // Quay lại LoginScreen
        Navigator.of(context).pop();
      }
    } else {
      SnackBarHelper.showError(context, result['error']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Username Field
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'Username',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),
            
            // Email Field
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),
            
            // Password Field
            TextField(
              controller: _passwordController,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _showPassword = !_showPassword),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),
            
            // Confirm Password Field
            TextField(
              controller: _confirmPasswordController,
              obscureText: !_showConfirmPassword,
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_showConfirmPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 24),
            
            // Sign Up Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _signUp,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('SIGN UP'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## Tính Năng Cải Tiến - Edit Product Pre-fill

### Khái Niệm

Trước đây khi chỉnh sửa sản phẩm, form fields hiển thị trống rỗng. Giờ đây khi bạn click Edit trên sản phẩm, tất cả thông tin cũ (name, brand, price, description) sẽ được tự động điền vào các field, bao gồm cả ảnh cũ.

### Quy Trình Pre-fill

```
1. User click Edit Product
   ↓
2. AddEditProductScreen được tạo với productId
   ↓
3. initState() gọi _loadProductData() bằng WidgetsBinding.addPostFrameCallback()
   (Đợi frame build xong trước khi gọi, tránh lỗi)
   ↓
4. _loadProductData() gọi ApiService.getProductById(productId)
   ↓
5. API trả về product object với tất cả thông tin
   ↓
6. setState() set các TextEditingController:
   - _nameController.text = product['name']
   - _brandController.text = product['brand']
   - _priceController.text = product['price'].toString()
   - _descriptionController.text = product['description']
   - _existingImageUrl = convertToFullUrl(product['image'])
   ↓
7. UI rebuild:
   - Text fields hiển thị giá trị cũ
   - Image.network() load ảnh cũ từ URL
   ↓
8. User có thể edit hoặc giữ nguyên + nhấn Update
```

### Code Highlights - AddEditProductScreen

```dart
class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String? _existingImageUrl;  // ← Lưu URL ảnh cũ
  
  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      // Delay gọi hàm cho đến khi frame build xong
      // Tránh lỗi "showDialog called in initState"
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadProductData();
      });
    }
  }

  Future<void> _loadProductData() async {
    LoadingDialog.show(context, 'Loading...');
    
    final result = await ApiService.getProductById(widget.productId!);
    
    if (mounted) {
      LoadingDialog.hide(context);
      
      if (result['success']) {
        final product = result['data'];
        
        setState(() {
          // Set tất cả field với dữ liệu cũ
          _nameController.text = product['name'] ?? '';
          _brandController.text = product['brand'] ?? '';
          _priceController.text = product['price']?.toString() ?? '';
          _descriptionController.text = product['description'] ?? '';
          
          // Convert URL: /uploads/xxx.jpg → http://192.168.1.27:3000/uploads/xxx.jpg
          if (product['image'] != null && product['image'].toString().isNotEmpty) {
            String imagePath = product['image'].toString();
            if (!imagePath.startsWith('http')) {
              imagePath = 'http://192.168.1.27:3000${imagePath.startsWith('/') ? '' : '/'}$imagePath';
            }
            _existingImageUrl = imagePath;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productId != null ? 'Edit Product' : 'Add Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Image Display
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: (_selectedImage != null || _webImageBytes != null)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: kIsWeb && _webImageBytes != null
                            ? Image.memory(_webImageBytes!, fit: BoxFit.cover)
                            : Image.file(_selectedImage!, fit: BoxFit.cover),
                      )
                    : (_existingImageUrl != null && _existingImageUrl!.isNotEmpty)
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            // ← Hiển thị ảnh cũ từ network URL
                            child: Image.network(
                              _existingImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.image_not_supported, color: Colors.grey[600]),
                                    const SizedBox(height: 8),
                                    Text('Image Error', style: TextStyle(color: Colors.grey[600])),
                                  ],
                                );
                              },
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt, color: Colors.grey[600], size: 40),
                              const SizedBox(height: 8),
                              Text('Add Photo', style: TextStyle(color: Colors.grey[600])),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Name TextField
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Product Name',
                hintText: 'e.g., iPhone 15 Pro',
                prefixIcon: const Icon(Icons.phone_android),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            // ... similar for brand, price, description
          ],
        ),
      ),
    );
  }
}
```

### Điểm Quan Trọng

✅ **WidgetsBinding.addPostFrameCallback()** = Gọi function sau khi frame build xong (tránh lỗi context)
✅ **setState()** = Cập nhật UI khi dữ liệu thay đổi
✅ **TextEditingController.text** = Set giá trị cho TextField
✅ **Image.network()** = Load ảnh từ URL
✅ **URL Conversion** = Chuyển relative path thành full URL (vì web không hiểu `/uploads/xxx`)

---

### Kiến Trúc Ứng Dụng

```
main.dart (Điểm vào)
   ↓
screens/ (UI Layers)
   ├─ LoginScreen
   ├─ SignUpScreen
   ├─ HomeScreen
   ├─ ProductsListScreen
   └─ ... (các màn hình khác)
   ↓
services/ (Logic Layer)
   ├─ ApiService (Gọi backend)
   └─ SecureStorageService (Lưu token)
   ↓
models/ (Data Layer)
   └─ User, Product (Cấu trúc dữ liệu)
   ↓
theme/ + utils/ (Config Layer)
   ├─ AppTheme (Thiết kế)
   ├─ Constants (Hằng số)
   └─ Helpers (Hàm tiện ích)
```

### Những Điều Cần Nhớ

✅ **Widget** = Mọi thứ là widget
✅ **StatelessWidget** = Tĩnh (UI không thay đổi)
✅ **StatefulWidget** = Động (có thể thay đổi)
✅ **setState()** = Cập nhật UI
✅ **FutureBuilder** = Xử lý async operations
✅ **Navigator** = Chuyển trang
✅ **ApiService** = Gọi backend
✅ **SecureStorageService** = Lưu token an toàn
✅ **WidgetsBinding.addPostFrameCallback()** = Delay function cho đến khi UI build xong
✅ **TextEditingController** = Quản lý giá trị text field
✅ **Image.network()** = Load ảnh từ URL

---

## Tóm Tắt Tính Năng Mới (Version 2.0)

| Tính Năng | Trước | Sau |
|-----------|--------|--------|
| **Đăng Ký Tài Khoản** | Admin tạo từ HomeScreen | User tự đăng ký qua SignUpScreen |
| **Edit Product** | Form trống | Pre-fill tất cả thông tin cũ + ảnh |
| **Code Organization** | User settings lẫn trong products.js | User settings riêng trong users.js |
| **Network Config** | Localhost (chỉ PC) | IP-based (mobile + PC) |
| **Auto-Refresh** | Không hoạt động | Hoạt động (fixed) |

---

## Kết Luận

Bạn đã hoàn thành một **CRUD Mobile App** đầy đủ với:
- **Backend API** RESTful, tổ chức rõ ràng
- **Frontend Flutter** đẹp, responsive
- **Android Deployment** hoạt động trên device
- **Tính năng Sign Up** cho user tự đăng ký
- **Edit Screen Pre-fill** giúp chỉnh sửa dễ dàng
- **Network Architecture** cho phép mobile kết nối backend qua Wi-Fi

Đây là nền tảng tốt để học thêm về:
- State management nâng cao (Provider, Riverpod, BLoC)
- Push notifications
- Offline sync
- Cloud deployment
- Testing (unit test, integration test)

Bạn có hiểu rõ về Flutter frontend chưa? Có câu hỏi gì không? 🚀

