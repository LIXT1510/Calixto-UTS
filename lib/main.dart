import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

// Model Menu
class Menu {
  final String nama;
  final int harga;
  final String emoji;
  final String kategori;

  Menu({
    required this.nama,
    required this.harga,
    required this.emoji,
    required this.kategori,
  });
}

// Model Pesanan
class Pesanan {
  final Menu menu;
  int jumlah;

  Pesanan({required this.menu, this.jumlah = 1});

  int get totalHarga => menu.harga * jumlah;
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Data menu lebih banyak
  List<Menu> daftarMenu = [
    Menu(nama: "Nasi Goreng", harga: 15000, emoji: "🍚", kategori: "Makanan"),
    Menu(nama: "Mie Ayam", harga: 12000, emoji: "🍜", kategori: "Makanan"),
    Menu(nama: "Sate Ayam", harga: 20000, emoji: "🍢", kategori: "Makanan"),
    Menu(nama: "Burger", harga: 25000, emoji: "🍔", kategori: "Makanan"),
    Menu(nama: "Es Teh", harga: 5000, emoji: "🥤", kategori: "Minuman"),
    Menu(nama: "Kopi", harga: 8000, emoji: "☕", kategori: "Minuman"),
    Menu(nama: "Buah", harga: 10000, emoji: "🍊", kategori: "Makanan"),
    Menu(nama: "Donat", harga: 7000, emoji: "🍩", kategori: "Dessert"),
  ];

  // List pesanan
  List<Pesanan> keranjang = [];

  void tambahPesanan(Menu menu) {
    setState(() {
      final index = keranjang.indexWhere((p) => p.menu.nama == menu.nama);
      if (index >= 0) {
        keranjang[index].jumlah++;
      } else {
        keranjang.add(Pesanan(menu: menu));
      }
    });
  }

  void kurangPesanan(Pesanan pesanan) {
    setState(() {
      pesanan.jumlah--;
      if (pesanan.jumlah <= 0) {
        keranjang.remove(pesanan);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Pemesanan',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MenuPage(
        daftarMenu: daftarMenu,
        keranjang: keranjang,
        tambahPesanan: tambahPesanan,
        kurangPesanan: kurangPesanan,
      ),
    );
  }
}

// View Menu
class MenuPage extends StatelessWidget {
  final List<Menu> daftarMenu;
  final List<Pesanan> keranjang;
  final Function(Menu) tambahPesanan;
  final Function(Pesanan) kurangPesanan;

  MenuPage({
    required this.daftarMenu,
    required this.keranjang,
    required this.tambahPesanan,
    required this.kurangPesanan,
  });

  final List<Color> warnaCard = [
    Colors.orangeAccent,
    Colors.lightBlueAccent,
    Colors.pinkAccent,
    Colors.greenAccent,
    Colors.yellowAccent,
    Colors.purpleAccent,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pilih Menu"),
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PesananPage(
                    keranjang: keranjang,
                    tambahPesanan: tambahPesanan,
                    kurangPesanan: kurangPesanan,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: GridView.builder(
        padding: EdgeInsets.all(10),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 4 / 3,
        ),
        itemCount: daftarMenu.length,
        itemBuilder: (context, index) {
          final menu = daftarMenu[index];
          return Card(
            color: warnaCard[index % warnaCard.length],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () => tambahPesanan(menu),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(menu.emoji, style: TextStyle(fontSize: 40)),
                    SizedBox(height: 8),
                    Text(
                      menu.nama,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      menu.kategori,
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    SizedBox(height: 5),
                    Text("Rp ${menu.harga}", style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// View Pesanan
class PesananPage extends StatelessWidget {
  final List<Pesanan> keranjang;
  final Function(Menu) tambahPesanan;
  final Function(Pesanan) kurangPesanan;

  PesananPage({
    required this.keranjang,
    required this.tambahPesanan,
    required this.kurangPesanan,
  });

  @override
  Widget build(BuildContext context) {
    int totalJumlahMenu = keranjang.fold(0, (sum, item) => sum + item.jumlah);
    int totalHargaMenu = keranjang.fold(
      0,
      (sum, item) => sum + item.totalHarga,
    );

    return Scaffold(
      appBar: AppBar(title: Text("Pesanan")),
      body: keranjang.isEmpty
          ? Center(child: Text("Belum ada pesanan"))
          : ListView(
              children: [
                ...keranjang.map((pesanan) {
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Text(
                        pesanan.menu.emoji,
                        style: TextStyle(fontSize: 35),
                      ),
                      title: Text(pesanan.menu.nama),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Harga: Rp ${pesanan.menu.harga}"),
                          Text("Jumlah: ${pesanan.jumlah}"),
                          Text("Total: Rp ${pesanan.totalHarga}"),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove, color: Colors.red),
                            onPressed: () => kurangPesanan(pesanan),
                          ),
                          IconButton(
                            icon: Icon(Icons.add, color: Colors.green),
                            onPressed: () => tambahPesanan(pesanan.menu),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                Divider(),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Total Jumlah Menu: $totalJumlahMenu",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "Total Harga Pesanan: Rp $totalHargaMenu",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
