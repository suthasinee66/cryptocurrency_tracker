import 'package:cryptocurrency/provider/crypto_provider.dart';
import 'package:cryptocurrency/screens/crypto_add_edit_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CryptoListScreen extends StatefulWidget {
  static const routeName = '/';
  const CryptoListScreen({super.key});

  @override
  State<CryptoListScreen> createState() => _CryptoListScreenState();
}

class _CryptoListScreenState extends State<CryptoListScreen> {
  String _selectedSort = 'marketCap';
  bool _ascending = false;

  @override
  Widget build(BuildContext context) {
    final cryptoProvider = context.watch<CryptoProvider>();
    final cryptos = cryptoProvider.cryptos;

    return Scaffold(
      backgroundColor: Color(0xFFE8E8E8),
      appBar: AppBar(
        title: const Text(
          'Cryptocurrency Tracker',
          style: TextStyle(fontSize: 14, color: Color(0xFFE8E8E8)),
        ),
        backgroundColor: Color(0xFF22303F),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedSort,
              dropdownColor: Color(0xFF22303F),
              items: const [
                DropdownMenuItem(
                  value: 'marketCap',
                  child: Text(
                    'มูลค่าตลาด',
                    style: TextStyle(fontSize: 12, color: Color(0xFFE8E8E8)),
                  ),
                ),
                DropdownMenuItem(
                  value: 'price',
                  child: Text(
                    'ราคา',
                    style: TextStyle(fontSize: 12, color: Color(0xFFE8E8E8)),
                  ),
                ),
                DropdownMenuItem(
                  value: 'name',
                  child: Text(
                    'ชื่อเหรียญ',
                    style: TextStyle(fontSize: 12, color: Color(0xFFE8E8E8)),
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedSort = value);
                  cryptoProvider.sortCryptos(value, ascending: _ascending);
                }
              },
            ),
          ),
          IconButton(
            icon: Icon(
              _ascending ? Icons.arrow_upward : Icons.arrow_downward,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () {
              setState(() => _ascending = !_ascending);
              cryptoProvider.sortCryptos(_selectedSort, ascending: _ascending);
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.cloud_download,
              color: Colors.white,
              size: 20,
            ),
            tooltip: 'อัปเดตจาก API',
            onPressed: () async {
              await cryptoProvider.fetchFromApi();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ อัปเดตข้อมูลจาก API สำเร็จ')),
              );
            },
          ),
        ],
      ),
      body: cryptos.isEmpty
          ? const Center(
              child: Text(
                'ยังไม่มีข้อมูลเหรียญ',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: cryptos.length,
              itemBuilder: (ctx, i) {
                final c = cryptos[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 3,
                  shadowColor: Colors.grey.withOpacity(0.3),
                  child: ListTile(
                    tileColor: Colors.white,
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundImage: c.image != null
                          ? NetworkImage(c.image!)
                          : const NetworkImage(
                              'https://assets.coingecko.com/coins/images/1/large/bitcoin.png',
                            ),
                      backgroundColor: Colors.transparent,
                    ),
                    title: Text(
                      '${c.name} (${c.symbol})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Text(
                      'ราคา: \$${c.price.toStringAsFixed(2)}\n'
                      'มูลค่ารวมตลาด: \$${c.marketCap.toStringAsFixed(0)}\n'
                      'วันที่เพิ่ม: ${DateFormat.yMMMd().format(c.date)}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 6,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blueGrey),
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              CryptoAddEditScreen.routeName,
                              arguments: c,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.redAccent,
                          ),
                          onPressed: () {
                            context.read<CryptoProvider>().deleteCrypto(c.id!);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF22303F),
        onPressed: () {
          Navigator.pushNamed(context, CryptoAddEditScreen.routeName);
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
