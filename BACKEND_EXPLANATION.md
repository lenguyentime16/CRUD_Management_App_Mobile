# 📚 GIẢI THÍCH CHI TIẾT BACKEND - CRUD MOBILE APP

## Mục Lục
1. [Tổng Quan](#tổng-quan)
2. [File server.js](#1-serverjs---file-chính-entry-point)
3. [Models](#2-models---định-nghĩa-cấu-trúc-dữ-liệu)
4. [Routes Users](#3-routesuserjs---các-api-cho-users)
5. [Routes Products](#4-routesproductsjs---các-api-cho-products)
6. [Khái Niệm Quan Trọng](#khái-niệm-quan-trọng)
7. [Tổng Hợp Endpoints](#tổng-hợp-các-endpoints)

---

## Tổng Quan

Đây là backend cho ứng dụng CRUD Mobile được xây dựng với:
- **Node.js + Express**: Framework web server
- **MongoDB + Mongoose**: Database
- **Multer**: Xử lý upload ảnh
- **Bcryptjs**: Mã hóa password
- **JWT**: Token authentication
- **CORS**: Cho phép Flutter app truy cập

### Kiến Trúc Thư Mục

```
backend/
├── server.js              # File chính, khởi động server
├── package.json           # Dependencies
├── models/
│   ├── User.js           # Schema cho users
│   └── Product.js        # Schema cho products
├── routes/
│   ├── users.js          # API endpoints cho users
│   └── products.js       # API endpoints cho products
├── uploads/              # Thư mục lưu ảnh upload
└── .env                  # Biến môi trường (port, MongoDB URI)
```

---

## 1. `server.js` - File Chính (Entry Point)

### Giải Thích Từng Phần

```javascript
require('dotenv').config();
```
**Ý Nghĩa:** Load biến môi trường từ file `.env`
- Ví dụ: `PORT=3000`, `MONGODB_URI=mongodb://localhost:27017/crud_mobile`
- Giúp không phải hardcode các giá trị nhạy cảm vào code

```javascript
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const path = require('path');
```

| Thư Viện | Ý Nghĩa |
|----------|---------|
| `express` | Framework để tạo HTTP API server |
| `mongoose` | Thư viện làm việc với MongoDB |
| `cors` | Cho phép requests từ các domain khác (Flutter app) |
| `path` | Xử lý đường dẫn file trên hệ thống |

```javascript
const usersRouter = require('./routes/users');
const productsRouter = require('./routes/products');
```
**Ý Nghĩa:** Import các router (nhóm endpoints) cho users và products

```javascript
const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
```

| Middleware | Ý Nghĩa |
|-----------|---------|
| `cors()` | Cho phép Flutter app truy cập server từ port khác |
| `express.json()` | Tự động parse JSON từ request body |
| `express.urlencoded()` | Parse form data từ request |

**Ví dụ:** Khi Flutter gửi:
```json
{
  "username": "john",
  "email": "john@example.com"
}
```
Express tự động chuyển thành object JavaScript

```javascript
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));
```

**Ý Nghĩa:** Cho phép truy cập ảnh từ thư mục `uploads`

**Ví dụ:**
- Ảnh lưu tại: `uploads/1729744123456-samsung-s25.jpg`
- Truy cập từ Flutter: `http://127.0.0.1:3000/uploads/1729744123456-samsung-s25.jpg`

```javascript
app.use('/api', usersRouter);
app.use('/api', productsRouter);
```

**Ý Nghĩa:** Đăng ký routes với prefix `/api`

**Ví dụ Endpoints:**
- `POST /api/users` → Tạo user (từ usersRouter)
- `GET /api/products` → Lấy products (từ productsRouter)

```javascript
mongoose.connect(MONGODB_URI)
    .then(() => {
        console.log('Connected to MongoDB');
        app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
    })
    .catch((err) => {
        console.error('MongoDB connection error', err);
        process.exit(1);
    });
```

**Quy Trình:**
1. Kết nối MongoDB
2. Nếu thành công → Khởi động Express server
3. Nếu thất bại → In lỗi + thoát chương trình

**Console Output:**
```
Connected to MongoDB
Server running on port 3000
```

---

## 2. Models - Định Nghĩa Cấu Trúc Dữ Liệu

### 2.1 `models/User.js`

**Ý Nghĩa:** Định nghĩa cấu trúc (schema) của collection "users" trong MongoDB

```javascript
const mongoose = require('mongoose');

const userSchema = new mongoose.Schema(
    {
        username: { type: String, required: true, trim: true },
        email: { type: String, required: true, trim: true, unique: true },
        password: { type: String, required: true },
        image: { type: String, default: '' }
    },
    { timestamps: true }
);
```

#### Giải Thích Từng Field

| Field | Loại | Yêu Cầu | Chi Tiết |
|-------|------|--------|---------|
| `username` | String | Bắt buộc | `trim: true` = xóa khoảng trắng đầu/cuối |
| `email` | String | Bắt buộc | `unique: true` = không được trùng lặp |
| `password` | String | Bắt buộc | Sẽ được mã hóa bằng bcrypt |
| `image` | String | Không | Đường dẫn ảnh đại diện |
| `timestamps` | Auto | - | Tự động thêm `createdAt`, `updatedAt` |

**Ví Dụ Document Trong MongoDB:**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "username": "john",
  "email": "john@example.com",
  "password": "$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36EqObG2",
  "image": "/uploads/1729744123456-avatar.jpg",
  "createdAt": "2025-10-29T10:30:00Z",
  "updatedAt": "2025-10-29T10:30:00Z"
}
```

```javascript
userSchema.methods.toJSON = function () {
    const obj = this.toObject();
    delete obj.password;
    return obj;
};
```

**Ý Nghĩa:** Khi convert User thành JSON để gửi cho Flutter, **bỏ password đi**

**Tại Sao Quan Trọng?**
- Không bao giờ gửi password cho client
- Nếu hacker intercept request, họ không lấy được password
- Password chỉ cần cho so sánh khi login

**Ví Dụ Gửi Cho Flutter:**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "username": "john",
  "email": "john@example.com",
  "image": "/uploads/1729744123456-avatar.jpg",
  "createdAt": "2025-10-29T10:30:00Z",
  "updatedAt": "2025-10-29T10:30:00Z"
  // password không có!
}
```

---

### 2.2 `models/Product.js`

**Ý Nghĩa:** Định nghĩa cấu trúc của collection "products" trong MongoDB

```javascript
const mongoose = require('mongoose');

const productSchema = new mongoose.Schema(
    {
        name: { type: String, required: true, trim: true },
        brand: { type: String, required: true, trim: true },
        price: { type: Number, required: true, min: 0 },
        description: { type: String, default: null },
        image: { type: String, default: null },
        inStock: { type: Boolean, default: true }
    },
    { timestamps: true }
);
```

#### Giải Thích Từng Field

| Field | Loại | Yêu Cầu | Chi Tiết |
|-------|------|--------|---------|
| `name` | String | Bắt buộc | Tên sản phẩm |
| `brand` | String | Bắt buộc | Thương hiệu |
| `price` | Number | Bắt buộc | `min: 0` = không được âm |
| `description` | String | Không | Mô tả chi tiết |
| `image` | String | Không | Đường dẫn ảnh sản phẩm |
| `inStock` | Boolean | Không | Mặc định `true` |
| `timestamps` | Auto | - | `createdAt`, `updatedAt` |

**Ví Dụ Document:**
```json
{
  "_id": "507f1f77bcf86cd799439012",
  "name": "Samsung Galaxy S25",
  "brand": "Samsung",
  "price": 999.99,
  "description": "Flagship smartphone 2025",
  "image": "/uploads/1729744123456-samsung-s25.jpg",
  "inStock": true,
  "createdAt": "2025-10-29T10:30:00Z",
  "updatedAt": "2025-10-29T10:30:00Z"
}
```

---

## 3. `routes/users.js` - Các API Cho Users

### 3.1 CREATE USER (POST /api/users)

**Ý Nghĩa:** Tạo tài khoản người dùng mới

```javascript
router.post('/users', upload.single('image'), async (req, res) => {
    try {
        const { username, email, password } = req.body;
        
        // 1. Validate bắt buộc
        if (!username || !email || !password) {
            return res.status(400).json({ error: 'username, email and password are required' });
        }

        // 2. Kiểm tra email trùng
        const exists = await User.findOne({ email });
        if (exists) return res.status(409).json({ error: 'Email already in use' });

        // 3. Mã hóa password
        const hashed = await bcrypt.hash(password, 10);
        
        // 4. Lấy tên file ảnh nếu có upload
        const image = req.file ? `/uploads/${req.file.filename}` : '';

        // 5. Tạo user mới
        const user = new User({ username, email, password: hashed, image });
        await user.save();

        // 6. Trả về user đã tạo
        res.status(201).json(user);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

#### Quy Trình Chi Tiết

1. **Nhận dữ liệu từ Flutter:**
```dart
// Flutter
await ApiService.createUser(
  username: 'john',
  email: 'john@example.com',
  password: '123456',
  imageFile: pickedFile
);
```

2. **Validate dữ liệu:**
   - Kiểm tra `username`, `email`, `password` có rỗng không?
   - Nếu thiếu → Return lỗi 400 (Bad Request)

3. **Kiểm tra email trùng:**
```javascript
const exists = await User.findOne({ email });
```
- Tìm xem email này đã tồn tại chưa?
- Nếu có → Return lỗi 409 (Conflict)

4. **Mã hóa password:**
```javascript
const hashed = await bcrypt.hash(password, 10);
```
- Password `123456` được mã hóa thành chuỗi hash dài
- Ví dụ: `$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36EqObG2`
- Không thể giải mã, chỉ có thể so sánh

5. **Lưu ảnh:**
- Nếu Flutter gửi ảnh → Multer lưu vào `uploads/`
- Tạo tên file unique: `1729744123456-avatar.jpg`
- Lưu đường dẫn vào database: `/uploads/1729744123456-avatar.jpg`

6. **Lưu vào MongoDB:**
```javascript
const user = new User({ username, email, password: hashed, image });
await user.save();
```

7. **Trả về cho Flutter:**
```json
{
  "_id": "507f1f77bcf86cd799439011",
  "username": "john",
  "email": "john@example.com",
  "image": "/uploads/1729744123456-avatar.jpg",
  "createdAt": "2025-10-29T10:30:00Z"
}
```

---

### 3.2 GET ALL USERS (GET /api/users)

```javascript
router.get('/users', async (req, res) => {
    try {
        const users = await User.find().sort({ createdAt: -1 });
        res.json(users);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:**
- Lấy **tất cả users** từ MongoDB
- `.sort({ createdAt: -1 })` = Sắp xếp theo ngày tạo (mới nhất trước)
- `-1` = giảm dần (descending)

**Ví Dụ Trả Về:**
```json
[
  {
    "_id": "507f1f77bcf86cd799439011",
    "username": "john",
    "email": "john@example.com",
    "createdAt": "2025-10-29T11:00:00Z"
  },
  {
    "_id": "507f1f77bcf86cd799439012",
    "username": "jane",
    "email": "jane@example.com",
    "createdAt": "2025-10-29T10:30:00Z"
  }
]
```

---

### 3.3 GET USER BY ID (GET /api/users/:id)

```javascript
router.get('/users/:id', async (req, res) => {
    try {
        const user = await User.findById(req.params.id);
        if (!user) return res.status(404).json({ error: 'Not found' });
        res.json(user);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Giải Thích:**
- `req.params.id` = Lấy ID từ URL
- Ví dụ: `GET /api/users/507f1f77bcf86cd799439011`
- `.findById()` = Tìm kiếm nhanh bằng ID

**Status Code:**
- 200 = Tìm thấy, trả về user
- 404 = Không tìm thấy user

---

### 3.4 UPDATE USER (PUT /api/users/:id)

```javascript
router.put('/users/:id', upload.single('image'), async (req, res) => {
    try {
        const { username, email, password } = req.body;
        const updates = {};

        // Chỉ cập nhật field nào được gửi
        if (username) updates.username = username;
        if (email) updates.email = email;
        if (password) updates.password = await bcrypt.hash(password, 10);
        if (req.file) updates.image = `/uploads/${req.file.filename}`;

        const user = await User.findByIdAndUpdate(
            req.params.id, 
            updates, 
            { new: true, runValidators: true }
        );
        
        if (!user) return res.status(404).json({ error: 'Not found' });
        res.json(user);
    } catch (err) {
        console.error(err);
        if (err.code === 11000) return res.status(409).json({ error: 'Email already in use' });
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:**
- Chỉ cập nhật field nào được gửi (optional update)
- `{ new: true }` = Trả về user sau khi update
- `runValidators: true` = Kiểm tra validation schema

**Ví Dụ:**
- Flutter gửi: `{ username: 'john_new', email: 'newemail@example.com' }`
- Backend chỉ update 2 field này, bỏ qua password, image

**Xử Lý Lỗi:**
- `err.code === 11000` = Email trùng (unique violation)
- Return 409 (Conflict)

---

### 3.5 DELETE USER (DELETE /api/users/:id)

```javascript
router.delete('/users/:id', async (req, res) => {
    try {
        const user = await User.findByIdAndDelete(req.params.id);
        if (!user) return res.status(404).json({ error: 'Not found' });
        res.json({ ok: true });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:**
- Xóa user khỏi MongoDB
- Trả về `{ ok: true }` nếu thành công
- Return 404 nếu user không tồn tại

---

### 3.6 LOGIN (POST /api/auth/login)

```javascript
router.post('/auth/login', async (req, res) => {
    try {
        const { email, password } = req.body;
        
        // 1. Tìm user theo email
        if (!email || !password) 
            return res.status(400).json({ error: 'email and password required' });

        const user = await User.findOne({ email });
        if (!user) return res.status(401).json({ error: 'Invalid credentials' });

        // 2. So sánh password
        const ok = await bcrypt.compare(password, user.password);
        if (!ok) return res.status(401).json({ error: 'Invalid credentials' });

        // 3. Tạo JWT token
        const token = jwt.sign(
            { id: user._id }, 
            process.env.JWT_SECRET || 'secret', 
            { expiresIn: '7d' }
        );
        
        // 4. Trả về token và user info
        res.json({ token, user });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

#### Quy Trình Login Chi Tiết

1. **Validate Input:**
```javascript
if (!email || !password) 
    return res.status(400).json({ error: 'email and password required' });
```

2. **Tìm User Theo Email:**
```javascript
const user = await User.findOne({ email });
if (!user) return res.status(401).json({ error: 'Invalid credentials' });
```

3. **So Sánh Password:**
```javascript
const ok = await bcrypt.compare(password, user.password);
if (!ok) return res.status(401).json({ error: 'Invalid credentials' });
```

**Ví Dụ:**
- User nhập: `password = "123456"`
- Database lưu: `password = "$2a$10$N9qo8uLOickgx..."`
- `bcrypt.compare()` so sánh: 
  - Mã hóa "123456" → `$2a$10$N9qo8uLOickgx...`
  - So sánh 2 hash → Khớp ✓

4. **Tạo JWT Token:**
```javascript
const token = jwt.sign(
    { id: user._id },           // Payload (dữ liệu trong token)
    'secret',                    // Secret key (để verify token)
    { expiresIn: '7d' }          // Hết hạn sau 7 ngày
);
```

**JWT Token Là Gì?**
- Token = chuỗi ký tự đặc biệt chứa user ID
- Ví dụ: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjUwN2YxZjc3YmNmODZjZDc5OTQzOTAxMSIsImlhdCI6MTY5ODU3NzIwMCwiZXhwIjoxNjk5MzU5MjAwfQ.tQz7kL...`
- Flutter lưu token, gửi lại khi request cần authentication

5. **Trả Về Cho Flutter:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "_id": "507f1f77bcf86cd799439011",
    "username": "john",
    "email": "john@example.com"
  }
}
```

---

## 4. `routes/products.js` - Các API Cho Products

### 4.1 CREATE PRODUCT (POST /api/products)

```javascript
router.post('/products', upload.single('image'), async (req, res) => {
    try {
        const { name, brand, price, description, inStock } = req.body;

        // 1. Validate bắt buộc
        if (!name || !brand || !price) {
            return res.status(400).json({ error: 'name, brand, and price are required' });
        }

        // 2. Lấy tên file ảnh nếu có upload
        const image = req.file ? `/uploads/${req.file.filename}` : null;

        console.log('Creating product:');
        console.log('  Name:', name);
        console.log('  File:', req.file ? req.file.filename : 'none');
        console.log('  Image path:', image);

        // 3. Tạo product
        const product = new Product({
            name,
            brand,
            price: parseFloat(price),  // Chuyển string thành number
            description,
            image,
            inStock: inStock !== 'false'  // Chuyển string thành boolean
        });

        await product.save();
        console.log('Product saved:', product);
        res.status(201).json(product);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:**
- Tạo product mới với ảnh
- `parseFloat(price)` = Chuyển string "999.99" thành number 999.99
- `inStock !== 'false'` = Form gửi "false" string, chuyển thành boolean false

**Ví Dụ Flow:**

1. Flutter gửi FormData:
```dart
final formData = FormData.fromMap({
  'name': 'iPhone 15 Pro',
  'brand': 'Apple',
  'price': '999.99',
  'description': 'Latest iPhone',
  'image': await MultipartFile.fromFile(imagePath)
});
```

2. Backend nhận và process:
- Multer lưu ảnh → `uploads/1729744123456-iphone-15-pro.jpg`
- Parse price: `"999.99"` → `999.99`
- Parse inStock: `"true"` → `true`

3. Lưu vào MongoDB và trả về:
```json
{
  "_id": "507f1f77bcf86cd799439012",
  "name": "iPhone 15 Pro",
  "brand": "Apple",
  "price": 999.99,
  "description": "Latest iPhone",
  "image": "/uploads/1729744123456-iphone-15-pro.jpg",
  "inStock": true,
  "createdAt": "2025-10-29T10:30:00Z"
}
```

---

### 4.2 GET ALL PRODUCTS (GET /api/products)

```javascript
router.get('/products', async (req, res) => {
    try {
        const products = await Product.find().sort({ createdAt: -1 });
        res.json(products);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:** Lấy tất cả products, sắp xếp theo ngày tạo (mới nhất trước)

---

### 4.3 GET PRODUCT BY ID (GET /api/products/:id)

```javascript
router.get('/products/:id', async (req, res) => {
    try {
        const product = await Product.findById(req.params.id);
        if (!product) return res.status(404).json({ error: 'Not found' });
        res.json(product);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:** Lấy chi tiết 1 product theo ID

---

### 4.4 UPDATE PRODUCT (PUT /api/products/:id)

```javascript
router.put('/products/:id', upload.single('image'), async (req, res) => {
    try {
        const { name, brand, price, description, inStock } = req.body;
        const updates = {};

        if (name) updates.name = name;
        if (brand) updates.brand = brand;
        if (price) updates.price = parseFloat(price);
        if (description) updates.description = description;
        if (inStock !== undefined) updates.inStock = inStock !== 'false';
        if (req.file) updates.image = `/uploads/${req.file.filename}`;

        const product = await Product.findByIdAndUpdate(
            req.params.id, 
            updates, 
            { new: true, runValidators: true }
        );
        
        if (!product) return res.status(404).json({ error: 'Not found' });
        res.json(product);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:** Cập nhật product, chỉ update field được gửi

---

### 4.5 DELETE PRODUCT (DELETE /api/products/:id)

```javascript
router.delete('/products/:id', async (req, res) => {
    try {
        const product = await Product.findByIdAndDelete(req.params.id);
        if (!product) return res.status(404).json({ error: 'Not found' });
        res.json({ ok: true });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:** Xóa product khỏi database

---

### 4.6 CHANGE PASSWORD (POST /api/users/:id/change-password)

```javascript
router.post('/users/:id/change-password', async (req, res) => {
    try {
        const { currentPassword, newPassword } = req.body;

        if (!currentPassword || !newPassword) {
            return res.status(400).json({ error: 'currentPassword and newPassword are required' });
        }

        // 1. Tìm user
        const user = await User.findById(req.params.id);
        if (!user) return res.status(404).json({ error: 'User not found' });

        // 2. Verify current password
        const isMatch = await bcrypt.compare(currentPassword, user.password);
        if (!isMatch) return res.status(401).json({ error: 'Current password is incorrect' });

        // 3. Hash new password
        user.password = await bcrypt.hash(newPassword, 10);
        await user.save();

        res.json({ ok: true, message: 'Password changed successfully' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Quy Trình:**
1. Validate input
2. Tìm user theo ID
3. So sánh current password với password đã lưu
4. Nếu khớp → Mã hóa password mới → Lưu
5. Trả về success

---

### 4.7 UPDATE USER PROFILE (PUT /api/users/:id/profile)

```javascript
router.put('/users/:id/profile', upload.single('image'), async (req, res) => {
    try {
        const { username, email } = req.body;
        const updates = {};

        if (username) updates.username = username;
        if (email) updates.email = email;
        if (req.file) updates.image = `/uploads/${req.file.filename}`;

        const user = await User.findByIdAndUpdate(
            req.params.id, 
            updates, 
            { new: true, runValidators: true }
        );
        
        if (!user) return res.status(404).json({ error: 'Not found' });
        res.json(user);
    } catch (err) {
        console.error(err);
        if (err.code === 11000) return res.status(409).json({ error: 'Email already in use' });
        res.status(500).json({ error: 'Server error' });
    }
});
```

**Ý Nghĩa:** Cập nhật profile user (username, email, avatar)

---

## Khái Niệm Quan Trọng

### 1. Bcrypt - Mã Hóa Password

```javascript
const hashed = await bcrypt.hash(password, 10);
```

**Tại Sao Cần Mã Hóa?**
- Nếu database bị leak, hacker không thể biết password
- Mã hóa là one-way (không thể giải mã)

**Cách Hoạt Động:**
```
Input: "123456"
↓
bcrypt hash (10 lần)
↓
Output: "$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36EqObG2"
```

**So Sánh Password:**
```javascript
const ok = await bcrypt.compare("123456", "$2a$10$...");
// true hoặc false
```

---

### 2. JWT Token - Authentication

```javascript
const token = jwt.sign({ id: user._id }, 'secret', { expiresIn: '7d' });
```

**Token Là Gì?**
- Chuỗi ký tự được server tạo ra chứa user ID
- Client lưu token, gửi lại khi request để xác thực

**Cấu Trúc JWT:**
```
Header.Payload.Signature
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjUwN2YxZjc3YmNmODZjZDc5OTQzOTAxMSIsImlhdCI6MTY5ODU3NzIwMCwiZXhwIjoxNjk5MzU5MjAwfQ.tQz7kL...
```

**Payload (Giải Mã):**
```json
{
  "id": "507f1f77bcf86cd799439011",
  "iat": 1698577200,
  "exp": 1699359200
}
```

**Quy Trình Xác Thực:**
1. User login → Server tạo token
2. Flutter lưu token vào secure storage
3. Khi request cần auth → Flutter gửi token
4. Server verify token (kiểm tra signature + expiry)
5. Nếu valid → Cho phép; Nếu invalid → Reject

---

### 3. Multer - Upload Ảnh

```javascript
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, path.join(__dirname, '..', 'uploads'));
    },
    filename: function (req, file, cb) {
        const name = Date.now() + '-' + file.originalname.replace(/\s+/g, '-');
        cb(null, name);
    }
});

const upload = multer({ storage: storage });
```

**Ý Nghĩa:**
- `destination` = Lưu file vào thư mục `uploads`
- `filename` = Tạo tên file unique: `timestamp + originalname`
  - Ví dụ: `1729744123456-samsung-s25.jpg`

**Cách Hoạt Động:**
1. Flutter gửi ảnh qua FormData
2. Multer nhận ảnh
3. Tạo tên file unique → Lưu vào `uploads/`
4. Trả về tên file
5. Backend lưu đường dẫn vào database: `/uploads/1729744123456-samsung-s25.jpg`

---

### 4. MongoDB vs SQL

| Aspect | MongoDB | SQL |
|--------|---------|-----|
| Unit | Document | Row |
| Field | Field | Column |
| Collection | Collection | Table |
| ID | `_id` | Primary Key |
| Joins | Embedding/References | Foreign Keys |
| Schema | Flexible | Strict |

**Ví Dụ MongoDB:**
```javascript
// MongoDB
const user = {
  _id: ObjectId("507f1f77bcf86cd799439011"),
  username: "john",
  email: "john@example.com",
  profile: {           // Nested object
    age: 25,
    city: "Hanoi"
  },
  orders: [            // Array reference
    ObjectId("507f1f77bcf86cd799439012"),
    ObjectId("507f1f77bcf86cd799439013")
  ]
}
```

---

## Tổng Hợp Các Endpoints

### User Endpoints

| HTTP | Endpoint | Ý Nghĩa | Body |
|------|----------|--------|------|
| POST | `/api/users` | Tạo user | `{ username, email, password, image }` |
| GET | `/api/users` | Lấy tất cả users | - |
| GET | `/api/users/:id` | Lấy 1 user | - |
| PUT | `/api/users/:id` | Chỉnh sửa user | `{ username, email, password, image }` |
| DELETE | `/api/users/:id` | Xóa user | - |
| POST | `/api/auth/login` | Đăng nhập | `{ email, password }` |
| POST | `/api/users/:id/change-password` | Đổi mật khẩu | `{ currentPassword, newPassword }` |
| PUT | `/api/users/:id/profile` | Cập nhật profile | `{ username, email, image }` |

**Note:** Các endpoint `/change-password` và `/profile` được tổ chức riêng biệt trong `users.js` theo quy ước REST API, không trộn lẫn với endpoints sản phẩm.

### Product Endpoints

| HTTP | Endpoint | Ý Nghĩa | Body |
|------|----------|--------|------|
| POST | `/api/products` | Tạo product | `{ name, brand, price, description, image, inStock }` |
| GET | `/api/products` | Lấy tất cả products | - |
| GET | `/api/products/:id` | Lấy 1 product | - |
| PUT | `/api/products/:id` | Chỉnh sửa product | `{ name, brand, price, description, image, inStock }` |
| DELETE | `/api/products/:id` | Xóa product | - |

---

## Status Code Thường Dùng

| Code | Meaning | Ý Nghĩa |
|------|---------|--------|
| 200 | OK | Thành công |
| 201 | Created | Tạo mới thành công |
| 400 | Bad Request | Dữ liệu không hợp lệ |
| 401 | Unauthorized | Không có quyền / Login thất bại |
| 404 | Not Found | Không tìm thấy resource |
| 409 | Conflict | Xung đột (ví dụ email trùng) |
| 500 | Server Error | Lỗi server |

---

## Cách Chạy Backend

```bash
# 1. Cài dependencies
npm install

# 2. Tạo file .env
# PORT=3000
# MONGODB_URI=mongodb://localhost:27017/crud_mobile
# JWT_SECRET=your-secret-key

# 3. Chạy server
npm start          # Production
npm run dev        # Development (auto-reload với nodemon)
```

---

## Kết Luận

Backend CRUD Mobile App sử dụng kiến trúc RESTful với:
- **Express** để tạo API endpoints
- **MongoDB + Mongoose** để lưu trữ dữ liệu
- **Bcryptjs** để bảo mật password
- **JWT** để authentication
- **Multer** để upload ảnh

Tất cả endpoints tuân theo HTTP standard với proper status codes và error handling. Flutter app gọi các endpoints này để thực hiện CRUD operations (Create, Read, Update, Delete).

### Cấu Trúc File Được Cải Thiện

- **`users.js`**: Chứa tất cả user-related endpoints (create, list, get, update, delete, login, change-password, update-profile)
- **`products.js`**: Chỉ chứa product-related endpoints (create, list, get, update, delete)

Điều này tuân theo nguyên tắc REST API clean architecture, mỗi resource type có route file riêng biệt, tránh file quá lớn và khó quản lý.

