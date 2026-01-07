import 'package:dio/dio.dart';
import 'package:so_ghi_no/models/con_no.dart';
import 'package:so_ghi_no/models/nguoi_dung.dart';

class ApiService {
  final Dio _dio = Dio();
  final String _baseUrl = 'https://6954e2ac1cd5294d2c7dc4fe.mockapi.io';

  // Lấy danh sách Con Nợ theo ID Người Dùng
  Future<List<ConNo>> getDanhSachConNo(String nguoiDungID) async {
    try {
      final response = await _dio.get('$_baseUrl/ConNo?chuNoId=$nguoiDungID');

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => ConNo.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Lỗi API: $e');
      return [];
    }
  }

// Thêm mới con nợ
  Future<bool> addConNo(ConNo conNo) async {
    try {
      final response = await _dio.post('$_baseUrl/ConNo', data: {
        "hoTen": conNo.hoTen,
        "soDienThoai": conNo.soDienThoai,
        "soTienNo": conNo.soTienNo,
        "ngayVay": conNo.ngayVay,
        "ghiChu": conNo.ghiChu,
        "chuNoId": conNo.chuNoId,
        "trangThai": conNo.trangThai,
      });
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('Lỗi thêm: $e');
      return false;
    }
  }

  // Cập nhật con nợ
  Future<bool> updateConNo(ConNo conNo) async {
    try {
      final response = await _dio.put('$_baseUrl/ConNo/${conNo.id}', data: {
        "hoTen": conNo.hoTen,
        "soDienThoai": conNo.soDienThoai,
        "soTienNo": conNo.soTienNo,
        "ngayVay": conNo.ngayVay,
        "ghiChu": conNo.ghiChu,
        "trangThai": conNo.trangThai,
        "chuNoId": conNo.chuNoId,
      });
      return response.statusCode == 200;
    } catch (e) {
      print('Lỗi sửa: $e');
      return false;
    }
  }

  // Xóa Con Nợ
  Future<bool> xoaConNo(String idConNo) async {
    try {
      final response = await _dio.delete('$_baseUrl/ConNo/$idConNo');
      return response.statusCode == 200;
    } catch (e) {
      print('Lỗi xóa: $e');
      return false;
    }
  }


  // Đăng nhập: Tìm người dùng có tài khoản và mật khẩu khớp
  Future<NguoiDung?> login(String taiKhoan, String matKhau) async {
    try {
      final response = await _dio.get('$_baseUrl/NguoiDung?taiKhoan=$taiKhoan&matKhau=$matKhau');
      
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        if (data.isNotEmpty) {
          return NguoiDung.fromJson(data[0]);
        }
      }
      return null;
    } catch (e) {
      print('Lỗi đăng nhập: $e');
      return null;
    }
  }

  // Đăng ký: Kiểm tra tài khoản đã tồn tại chưa
  Future<bool> checkUserExist(String taiKhoan) async {
    try {
      final response = await _dio.get('$_baseUrl/NguoiDung?taiKhoan=$taiKhoan');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.isNotEmpty;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Đăng ký tài khoản mới
  Future<bool> register(NguoiDung user) async {
    try {
      final response = await _dio.post('$_baseUrl/NguoiDung', data: {
        "taiKhoan": user.taiKhoan,
        "matKhau": user.matKhau,
        "hoTen": user.hoTen,
      });
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('Lỗi đăng ký: $e');
      return false;
    }
  }
}