class NguoiDung {
  final String id;
  final String taiKhoan;
  final String matKhau;
  final String hoTen;

  NguoiDung({
    required this.id,
    required this.taiKhoan,
    required this.matKhau,
    required this.hoTen,
  });

  factory NguoiDung.fromJson(Map<String, dynamic> json) {
    return NguoiDung(
      id: json['id'] as String,
      taiKhoan: json['taiKhoan'] as String,
      matKhau: json['matKhau'] as String,
      hoTen: json['hoTen'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taiKhoan': taiKhoan,
      'matKhau': matKhau,
      'hoTen': hoTen,
    };
  }
}