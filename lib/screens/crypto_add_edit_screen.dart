import 'package:cryptocurrency/models/cryptocurrency.dart';
import 'package:cryptocurrency/provider/crypto_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CryptoAddEditScreen extends StatefulWidget {
  static const routeName = '/add-edit';
  const CryptoAddEditScreen({super.key});

  @override
  State<CryptoAddEditScreen> createState() => _CryptoAddEditScreenState();
}

class _CryptoAddEditScreenState extends State<CryptoAddEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _symbolController;
  late final TextEditingController _nameController;
  late final TextEditingController _marketCapController;
  late final TextEditingController _priceController;
  late final TextEditingController _supplyController;
  late Cryptocurrency _crypto;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Cryptocurrency) {
      _crypto = args;
    } else {
      _crypto = Cryptocurrency(
        id: null,
        symbol: '',
        name: '',
        marketCap: 0,
        price: 0,
        circulatingSupply: 0,
        date: DateTime.now(),
      );
    }

    _symbolController = TextEditingController(text: _crypto.symbol);
    _nameController = TextEditingController(text: _crypto.name);
    _marketCapController = TextEditingController(
      text: _crypto.marketCap.toString(),
    );
    _priceController = TextEditingController(text: _crypto.price.toString());
    _supplyController = TextEditingController(
      text: _crypto.circulatingSupply.toString(),
    );
  }

  @override
  void dispose() {
    _symbolController.dispose();
    _nameController.dispose();
    _marketCapController.dispose();
    _priceController.dispose();
    _supplyController.dispose();
    super.dispose();
  }

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CryptoProvider>();

    final newCrypto = Cryptocurrency(
      id: _crypto.id,
      symbol: _symbolController.text.trim(),
      name: _nameController.text.trim(),
      marketCap: double.tryParse(_marketCapController.text) ?? 0,
      price: double.tryParse(_priceController.text) ?? 0,
      circulatingSupply: double.tryParse(_supplyController.text) ?? 0,
      image: _crypto.image,
      date: DateTime.now(),
    );

    if (_crypto.id == null) {
      await provider.addCrypto(
        newCrypto.symbol,
        newCrypto.name,
        newCrypto.marketCap,
        newCrypto.price,
        newCrypto.circulatingSupply,
        newCrypto.date,
        image: newCrypto.image,
      );
    } else {
      await provider.updateCrypto(_crypto.id!, newCrypto);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE8E8E8),
      appBar: AppBar(
        backgroundColor: Color(0xFF22303F),
        iconTheme: IconThemeData(color: Color(0xFFE8E8E8)),
        title: Text(
          _crypto.id == null
              ? 'เพิ่ม Cryptocurrency'
              : 'แก้ไข: ${_crypto.name}',
          style: TextStyle(color: Color(0xFFE8E8E8)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _symbolController,
                decoration: const InputDecoration(labelText: 'Symbol'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'กรุณากรอก Symbol'
                    : null,
              ),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'กรุณากรอก Name'
                    : null,
              ),
              TextFormField(
                controller: _marketCapController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Market Cap'),
                validator: (value) => double.tryParse(value ?? '') == null
                    ? 'กรุณากรอกตัวเลขที่ถูกต้อง'
                    : null,
              ),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price'),
                validator: (value) => double.tryParse(value ?? '') == null
                    ? 'กรุณากรอกตัวเลขที่ถูกต้อง'
                    : null,
              ),
              TextFormField(
                controller: _supplyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Circulating Supply',
                ),
                validator: (value) => double.tryParse(value ?? '') == null
                    ? 'กรุณากรอกตัวเลขที่ถูกต้อง'
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF22303F), // สีพื้นปุ่ม
                  foregroundColor: Color(0xFFE8E8E8), // สีตัวอักษร
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25), // มุมโค้ง
                  ),
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'บันทึก',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
