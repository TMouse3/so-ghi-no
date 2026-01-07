import 'package:flutter/material.dart';
import '../models/nguoi_dung.dart';
import '../api/api_service.dart';

class FormDangKy extends StatefulWidget {
  const FormDangKy({super.key});

  @override
  State<FormDangKy> createState() => _FormDangKyState();
}

class _FormDangKyState extends State<FormDangKy> {
  final _formKey = GlobalKey<FormState>();
  final _hoTenCtrl = TextEditingController();
  final _taiKhoanCtrl = TextEditingController();
  final _matKhauCtrl = TextEditingController();
  final _xacNhanCtrl = TextEditingController();

  bool _isHiddenMatKhau = true;
  bool _isHiddenXacNhan = true;
  bool _isLoading = false;

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final api = ApiService();

      bool exists = await api.checkUserExist(_taiKhoanCtrl.text);
      if (exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tài khoản này đã có người dùng!'), backgroundColor: Colors.red),
          );
          setState(() => _isLoading = false);
        }
        return;
      }

      final newUser = NguoiDung(
        id: '', 
        taiKhoan: _taiKhoanCtrl.text,
        matKhau: _matKhauCtrl.text,
        hoTen: _hoTenCtrl.text,
      );

      bool success = await api.register(newUser);

      setState(() => _isLoading = false);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đăng ký thành công! Vui lòng đăng nhập.'), backgroundColor: Colors.green),
        );
        Navigator.pop(context); 
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đăng ký thất bại, thử lại sau.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // AppBar đè lên ảnh nền
      appBar: AppBar(
        title: const Text("Đăng ký tài khoản", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: NetworkImage("https://images.unsplash.com/photo-1451187580459-43490279c0fa?q=80&w=2070&auto=format&fit=crop"),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: Colors.white.withOpacity(0.95),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "TẠO TÀI KHOẢN",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                      ),
                      const SizedBox(height: 20),
                      
                      TextFormField(
                        controller: _hoTenCtrl,
                        decoration: InputDecoration(
                          labelText: "Họ tên",
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (val) => val!.isEmpty ? 'Vui lòng nhập họ tên' : null,
                      ),
                      const SizedBox(height: 15),

                      TextFormField(
                        controller: _taiKhoanCtrl,
                        decoration: InputDecoration(
                          labelText: "Tài khoản",
                          prefixIcon: const Icon(Icons.account_circle),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Nhập tài khoản';
                          if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(val)) {
                            return 'Tài khoản chỉ chứa chữ và số không dấu';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      TextFormField(
                        controller: _matKhauCtrl,
                        obscureText: _isHiddenMatKhau,
                        decoration: InputDecoration(
                          labelText: "Mật khẩu",
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: IconButton(
                            icon: Icon(_isHiddenMatKhau ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _isHiddenMatKhau = !_isHiddenMatKhau),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Nhập mật khẩu';
                          if (val.length < 6) return 'Mật khẩu phải từ 6 ký tự trở lên';
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      TextFormField(
                        controller: _xacNhanCtrl,
                        obscureText: _isHiddenXacNhan,
                        decoration: InputDecoration(
                          labelText: "Nhập lại mật khẩu",
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: IconButton(
                            icon: Icon(_isHiddenXacNhan ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _isHiddenXacNhan = !_isHiddenXacNhan),
                          ),
                        ),
                        validator: (val) {
                          if (val != _matKhauCtrl.text) return "Mật khẩu xác nhận không khớp";
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),

                      SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text("Đăng ký", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}