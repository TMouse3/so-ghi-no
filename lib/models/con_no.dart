class ConNo {
  final String id;
  final String hoTen;
  final String soDienThoai;
  final double soTienNo;
  final String ngayVay;
  final String ghiChu;
  final String trangThai;
  final String chuNoId;

  ConNo({
    required this.id,
    required this.hoTen,
    required this.soDienThoai,
    required this.soTienNo,
    required this.ngayVay,
    required this.ghiChu,
    required this.trangThai,
    required this.chuNoId,
  });

  factory ConNo.fromJson(Map<String, dynamic> json) {
    return ConNo(
      id: json['id'] as String,
      hoTen: json['hoTen'] as String,
      soDienThoai: json['soDienThoai'] as String,
      soTienNo: (json['soTienNo'] as num).toDouble(),
      ngayVay: json['ngayVay'] as String,
      ghiChu: json['ghiChu'] as String,
      trangThai: json['trangThai'] as String,
      chuNoId: (json['chuNoID'] ?? '') as String,
    );
  }
}