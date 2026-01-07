import 'package:flutter/material.dart';
import '../models/con_no.dart';
import '../api/api_service.dart';

class FormConNoScreen extends StatefulWidget {
  final String currentUserID;
  final ConNo? conNo;

  const FormConNoScreen({super.key, required this.currentUserID, this.conNo});

  @override
  State<FormConNoScreen> createState() => _FormConNoScreenState();
}

class _FormConNoScreenState extends State<FormConNoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _moneyCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _noteCtrl;
  late TextEditingController _dateCtrl;
  String _selectedStatus = 'DangNo';

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.conNo?.hoTen ?? '');
    _moneyCtrl = TextEditingController(text: widget.conNo?.soTienNo.toString() ?? '');
    _phoneCtrl = TextEditingController(text: widget.conNo?.soDienThoai ?? ''); 
    _noteCtrl = TextEditingController(text: widget.conNo?.ghiChu ?? '');
    
    String today = DateTime.now().toString().split(' ')[0];
    _dateCtrl = TextEditingController(text: widget.conNo?.ngayVay ?? today);

    if (widget.conNo != null) {
      _selectedStatus = widget.conNo!.trangThai;
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dateCtrl.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      final newConNo = ConNo(
        id: widget.conNo?.id ?? '', 
        hoTen: _nameCtrl.text.trim(),
        soTienNo: double.parse(_moneyCtrl.text),
        soDienThoai: _phoneCtrl.text.trim(),
        ngayVay: _dateCtrl.text,
        ghiChu: _noteCtrl.text.trim(),
        chuNoId: widget.currentUserID,
        trangThai: _selectedStatus,
      );

      bool success;
      if (widget.conNo == null) {
        success = await ApiService().addConNo(newConNo);
      } else {
        success = await ApiService().updateConNo(newConNo);
      }

      if (success && mounted) {
        Navigator.pop(context, true);
      } else if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Có lỗi xảy ra, vui lòng thử lại!')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.conNo == null ? "Thêm mới con nợ" : "Sửa thông tin con nợ")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "Họ tên", border: OutlineInputBorder()),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập họ tên';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _moneyCtrl,
                decoration: const InputDecoration(labelText: "Số tiền", border: OutlineInputBorder(), suffixText: 'VND'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Vui lòng nhập số tiền';
                  final money = double.tryParse(value);
                  if (money == null) return 'Tiền phải là số hợp lệ';
                  if (money < 1000) return 'Số tiền tối thiểu là 1000 đ';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(
                  labelText: "Số điện thoại", 
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Vui lòng nhập số điện thoại';
                  final phoneRegex = RegExp(r'^0\d{9}$');
                  if (!phoneRegex.hasMatch(value)) return 'SĐT phải có 10 số và bắt đầu bằng 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: _selectDate,
                decoration: const InputDecoration(
                  labelText: "Ngày vay", 
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(labelText: "Trạng thái", border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'DangNo', child: Text('Đang nợ', style: TextStyle(color: Colors.red))),
                  DropdownMenuItem(value: 'DaTra', child: Text('Đã trả', style: TextStyle(color: Colors.green))),
                ],
                onChanged: (v) => setState(() => _selectedStatus = v!),
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(labelText: "Ghi chú", border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text("Lưu", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}