import 'package:flutter/material.dart';
import '../models/con_no.dart';
import '../models/nguoi_dung.dart';
import '../api/api_service.dart';
import 'form_con_no.dart';
import 'form_dang_nhap.dart';

class DanhSachConNo extends StatefulWidget {
  final NguoiDung currentUser; // Nhận user thật từ form đăng nhập

  const DanhSachConNo({super.key, required this.currentUser});

  @override
  State<DanhSachConNo> createState() => _DanhSachConNoState();
}

class _DanhSachConNoState extends State<DanhSachConNo> {
  final ApiService _apiService = ApiService();
  List<ConNo> _allData = [];
  List<ConNo> _displayData = [];
  
  String _searchQuery = "";
  String _filterStatus = "All";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _apiService.getDanhSachConNo(widget.currentUser.id);
    setState(() {
      _allData = data;
      _applyFilter();
    });
  }

  void _applyFilter() {
    setState(() {
      _displayData = _allData.where((item) {
        bool matchName = item.hoTen.toLowerCase().contains(_searchQuery.toLowerCase());
        bool matchStatus = _filterStatus == "All" || item.trangThai == _filterStatus;
        return matchName && matchStatus;
      }).toList();
    });
  }

  double get _tongTienNo {
    double sum = 0;
    for (var item in _allData) {
      if (item.trangThai == 'DangNo') sum += item.soTienNo;
    }
    return sum;
  }

  void _openForm({ConNo? conNo}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormConNoScreen(currentUserID: widget.currentUser.id, conNo: conNo),
      ),
    );
    if (result == true) _loadData();
  }

  Future<void> _confirmDelete(String id, String name) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc muốn xóa "$name" khỏi sổ nợ không?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Hủy'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Xóa luôn', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                Navigator.of(context).pop();
                await _apiService.xoaConNo(id);
                _loadData();
              },
            ),
          ],
        );
      },
    );
  }

  void _fakeCall(String name, String phone) {
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không có số điện thoại của $name!'), backgroundColor: Colors.orange),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.phone_in_talk, color: Colors.white),
            const SizedBox(width: 10),
            Flexible(child: Text('Đang gọi cho $name ($phone)...')),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _logout() {
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(builder: (context) => const FormDangNhap())
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Sổ Ghi Nợ"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,

        flexibleSpace: Container(
          decoration: const BoxDecoration(
          image: DecorationImage(
          image: NetworkImage("https://images.unsplash.com/photo-1451187580459-43490279c0fa?q=80&w=2070&auto=format&fit=crop"),
          fit: BoxFit.cover,
      ),
    ),
        ),
      ),

      // Menu Drawer
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.blueAccent,
                image: DecorationImage(
                  image: NetworkImage("https://images.unsplash.com/photo-1451187580459-43490279c0fa?q=80&w=2070&auto=format&fit=crop"),
                  fit: BoxFit.cover,
                ),
              ),
              accountName: Text(
                widget.currentUser.hoTen,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              accountEmail: Text("Tài khoản: ${widget.currentUser.taiKhoan}"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  widget.currentUser.hoTen.isNotEmpty ? widget.currentUser.hoTen[0].toUpperCase() : "A",
                  style: const TextStyle(fontSize: 24, color: Colors.blueAccent),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Đăng xuất", style: TextStyle(color: Colors.red)),
              onTap: _logout,
            ),
          ],
        ),
      ),
      
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Tổng tiền đang bị nợ:", style: TextStyle(color: Colors.red, fontSize: 16)),
                Text(
                  "${_tongTienNo.toStringAsFixed(0)} đ",
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
                ),
              ],
            ),
          ),
          Divider(color: Colors.grey[300], height: 1),
          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Tìm tên...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    ),
                    onChanged: (val) {
                      _searchQuery = val;
                      _applyFilter();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filterStatus,
                      items: const [
                        DropdownMenuItem(value: "All", child: Text("Tất cả")),
                        DropdownMenuItem(value: "DangNo", child: Text("Đang nợ")),
                        DropdownMenuItem(value: "DaTra", child: Text("Đã trả")),
                      ],
                      onChanged: (val) {
                        setState(() { _filterStatus = val!; _applyFilter(); });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: _displayData.length,
              itemBuilder: (context, index) {
                final item = _displayData[index];
                bool isDaTra = item.trangThai == 'DaTra';

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: isDaTra ? Colors.green.shade50.withOpacity(0.8) : Colors.white,
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: isDaTra ? Colors.green : Colors.blueAccent,
                          child: Text(
                            item.hoTen.isNotEmpty ? item.hoTen[0].toUpperCase() : '?',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          item.hoTen, 
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isDaTra ? Colors.grey[700] : Colors.black,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  "${item.soTienNo.toStringAsFixed(0)} đ",
                                  style: TextStyle(color: isDaTra ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isDaTra ? Colors.green.shade100 : Colors.red.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    isDaTra ? "Đã Trả" : "Đang Nợ",
                                    style: TextStyle(
                                      color: isDaTra ? Colors.green[800] : Colors.red[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    item.soDienThoai.isNotEmpty ? item.soDienThoai : "---",
                                    style: TextStyle(fontSize: 13, color: Colors.grey[800]),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    item.ngayVay.isNotEmpty ? item.ngayVay : "---",
                                    style: TextStyle(fontSize: 13, color: Colors.grey[800]),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            if (item.ghiChu.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  "Ghi chú: ${item.ghiChu}",
                                  style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.grey[700]),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (!isDaTra)
                              TextButton.icon(
                                icon: const Icon(Icons.call, size: 20, color: Colors.green),
                                label: const Text("Gọi", style: TextStyle(color: Colors.green)),
                                onPressed: () => _fakeCall(item.hoTen, item.soDienThoai),
                              ),
                            if (!isDaTra)
                              TextButton.icon(
                                icon: const Icon(Icons.edit, size: 20, color: Colors.orange),
                                label: const Text("Sửa", style: TextStyle(color: Colors.orange)),
                                onPressed: () => _openForm(conNo: item),
                              ),
                            TextButton.icon(
                              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                              label: const Text("Xóa", style: TextStyle(color: Colors.red)),
                              onPressed: () => _confirmDelete(item.id, item.hoTen),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}