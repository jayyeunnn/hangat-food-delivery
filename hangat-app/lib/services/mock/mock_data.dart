import '../../models/restaurant.dart';
import '../../models/menu_category.dart';
import '../../models/menu_item.dart';
import '../../models/address.dart';
import '../../models/promo_result.dart';

/// Data dummy untuk mode portofolio (tanpa backend).
/// Foto memakai Unsplash; CachedNetworkImage punya fallback gradient
/// kalau URL gagal dimuat.
class MockData {
  MockData._();

  static const _img = 'https://images.unsplash.com/';

  // ── Restoran (kategori tanpa item — dipakai list & detail header) ──────────
  static final List<Restaurant> restaurants = [
    Restaurant(
      id: 'r1',
      ownerId: 'o1',
      name: 'Warung Bu Tini',
      description: 'Masakan rumahan khas Nusantara, dimasak fresh setiap hari dengan resep turun-temurun.',
      imageUrl: '${_img}photo-1596797038530-2c107229654b?w=800&q=80',
      address: 'Jl. Sudirman No.12, Batam Kota',
      latitude: 1.1289, longitude: 104.0512,
      isOpen: true, rating: 4.8, totalReviews: 124,
      distanceKm: 0.1, deliveryFee: 5000,
      categories: const [
        MenuCategory(id: 'c1', name: 'Nasi'),
        MenuCategory(id: 'c2', name: 'Lauk'),
        MenuCategory(id: 'c3', name: 'Minuman'),
      ],
    ),
    Restaurant(
      id: 'r2',
      ownerId: 'o2',
      name: 'Bakso Pak Kumis',
      description: 'Bakso urat & mie ayam legendaris sejak 2005. Kuah kaldu sapi asli.',
      imageUrl: '${_img}photo-1569718212165-3a8278d5f624?w=800&q=80',
      address: 'Komplek Ruko Penuin Center Blok A No.3, Batam',
      latitude: 1.1521, longitude: 104.0201,
      isOpen: true, rating: 4.6, totalReviews: 88,
      distanceKm: 4.36, deliveryFee: 10000,
      categories: const [
        MenuCategory(id: 'c4', name: 'Bakso'),
        MenuCategory(id: 'c5', name: 'Mie'),
      ],
    ),
    Restaurant(
      id: 'r3',
      ownerId: 'o3',
      name: 'Sate Madura Cak Hadi',
      description: 'Sate ayam & kambing bumbu kacang spesial, dibakar arang.',
      imageUrl: '${_img}photo-1529563021893-cc83c992d75d?w=800&q=80',
      address: 'Jl. Imam Bonjol No.45, Nagoya, Batam',
      latitude: 1.1467, longitude: 104.0289,
      isOpen: true, rating: 4.9, totalReviews: 203,
      distanceKm: 1.2, deliveryFee: 5000,
      categories: const [
        MenuCategory(id: 'c6', name: 'Sate'),
        MenuCategory(id: 'c7', name: 'Nasi'),
        MenuCategory(id: 'c8', name: 'Minuman'),
      ],
    ),
    Restaurant(
      id: 'r4',
      ownerId: 'o4',
      name: 'Kopi Kenangan Senja',
      description: 'Kopi susu gula aren, manual brew, dan camilan teman ngopi.',
      imageUrl: '${_img}photo-1554118811-1e0d58224f24?w=800&q=80',
      address: 'Ruko Botania 2 Blok C No.8, Batam',
      latitude: 1.1198, longitude: 104.0445,
      isOpen: true, rating: 4.7, totalReviews: 156,
      distanceKm: 2.0, deliveryFee: 10000,
      categories: const [
        MenuCategory(id: 'c9', name: 'Minuman'),
        MenuCategory(id: 'c10', name: 'Snack'),
      ],
    ),
    Restaurant(
      id: 'r5',
      ownerId: 'o5',
      name: 'Ayam Geprek Bensu',
      description: 'Ayam geprek sambal level 1-5, crispy dan pedas nampol.',
      imageUrl: '${_img}photo-1562967914-608f82629710?w=800&q=80',
      address: 'Jl. Raja Ali Haji No.22, Lubuk Baja, Batam',
      latitude: 1.1389, longitude: 104.0156,
      isOpen: true, rating: 4.5, totalReviews: 312,
      distanceKm: 3.1, deliveryFee: 10000,
      categories: const [
        MenuCategory(id: 'c11', name: 'Nasi'),
        MenuCategory(id: 'c12', name: 'Minuman'),
      ],
    ),
    Restaurant(
      id: 'r6',
      ownerId: 'o6',
      name: 'Es Teler 77 Mega',
      description: 'Es teler, es campur, dan aneka dessert segar khas Indonesia.',
      imageUrl: '${_img}photo-1488900128323-21503983a07e?w=800&q=80',
      address: 'Mega Mall Lt.1, Batam Center',
      latitude: 1.1312, longitude: 104.0533,
      isOpen: false, rating: 4.4, totalReviews: 97,
      distanceKm: 0.5, deliveryFee: 5000,
      categories: const [
        MenuCategory(id: 'c13', name: 'Dessert'),
        MenuCategory(id: 'c14', name: 'Minuman'),
      ],
    ),
  ];

  // ── Menu per restoran (kategori dengan item) ───────────────────────────────
  static final Map<String, List<MenuCategory>> menus = {
    'r1': [
      MenuCategory(id: 'c1', name: 'Nasi', items: [
        _item('m1', 'r1', 'c1', 'Nasi Goreng Spesial', 'Telur, ayam suwir, kerupuk, acar segar', 20000,
            '${_img}photo-1603133872878-684f208fb84b?w=400&q=80'),
        _item('m2', 'r1', 'c1', 'Nasi Ayam Geprek', 'Ayam geprek sambal bawang + nasi + lalapan', 18000,
            '${_img}photo-1562967914-608f82629710?w=400&q=80'),
      ]),
      MenuCategory(id: 'c2', name: 'Lauk', items: [
        _item('m3', 'r1', 'c2', 'Ayam Bakar Madu', 'Ayam bakar bumbu madu, setengah ekor', 25000,
            '${_img}photo-1598103442097-8b74394b95c6?w=400&q=80'),
        _item('m4', 'r1', 'c2', 'Tempe Orek', 'Tempe orek manis pedas', 8000,
            '${_img}photo-1564834724105-918b73d1b9e0?w=400&q=80'),
      ]),
      MenuCategory(id: 'c3', name: 'Minuman', items: [
        _item('m5', 'r1', 'c3', 'Es Teh Manis', 'Teh manis dingin segar', 5000,
            '${_img}photo-1556679343-c7306c1976bc?w=400&q=80'),
        _item('m6', 'r1', 'c3', 'Es Jeruk', 'Jeruk peras asli', 7000,
            '${_img}photo-1621263764928-df1444c5e859?w=400&q=80', available: false),
      ]),
    ],
    'r2': [
      MenuCategory(id: 'c4', name: 'Bakso', items: [
        _item('m7', 'r2', 'c4', 'Bakso Urat Jumbo', 'Bakso urat besar + bihun + sayur', 18000,
            '${_img}photo-1547928576-b822bc410bdf?w=400&q=80'),
        _item('m8', 'r2', 'c4', 'Bakso Campur', 'Bakso halus, urat, tahu, telur', 22000,
            '${_img}photo-1569718212165-3a8278d5f624?w=400&q=80'),
      ]),
      MenuCategory(id: 'c5', name: 'Mie', items: [
        _item('m9', 'r2', 'c5', 'Mie Ayam Bakso', 'Mie ayam + 3 bakso', 20000,
            '${_img}photo-1612927601601-6638404737ce?w=400&q=80'),
        _item('m10', 'r2', 'c5', 'Es Teh Tawar', 'Teh tawar dingin', 4000,
            '${_img}photo-1556679343-c7306c1976bc?w=400&q=80'),
      ]),
    ],
    'r3': [
      MenuCategory(id: 'c6', name: 'Sate', items: [
        _item('m11', 'r3', 'c6', 'Sate Ayam (10 tusuk)', 'Sate ayam bumbu kacang + lontong', 25000,
            '${_img}photo-1529563021893-cc83c992d75d?w=400&q=80'),
        _item('m12', 'r3', 'c6', 'Sate Kambing (10 tusuk)', 'Sate kambing muda + kecap', 35000,
            '${_img}photo-1529563021893-cc83c992d75d?w=400&q=80'),
      ]),
      MenuCategory(id: 'c7', name: 'Nasi', items: [
        _item('m13', 'r3', 'c7', 'Nasi Putih', 'Nasi putih hangat', 5000, null),
      ]),
      MenuCategory(id: 'c8', name: 'Minuman', items: [
        _item('m14', 'r3', 'c8', 'Es Jeruk', 'Jeruk peras segar', 7000,
            '${_img}photo-1621263764928-df1444c5e859?w=400&q=80'),
      ]),
    ],
    'r4': [
      MenuCategory(id: 'c9', name: 'Minuman', items: [
        _item('m15', 'r4', 'c9', 'Kopi Susu Gula Aren', 'Espresso + susu + gula aren', 18000,
            '${_img}photo-1461023058943-07fcbe16d735?w=400&q=80'),
        _item('m16', 'r4', 'c9', 'Americano', 'Kopi hitam manual brew', 15000,
            '${_img}photo-1521302080334-4bebac2763a6?w=400&q=80'),
      ]),
      MenuCategory(id: 'c10', name: 'Snack', items: [
        _item('m17', 'r4', 'c10', 'Pisang Goreng Coklat', 'Pisang goreng topping coklat keju', 12000,
            '${_img}photo-1606755962773-d324e0a13086?w=400&q=80'),
      ]),
    ],
    'r5': [
      MenuCategory(id: 'c11', name: 'Nasi', items: [
        _item('m18', 'r5', 'c11', 'Geprek Original', 'Ayam geprek sambal bawang + nasi', 16000,
            '${_img}photo-1562967914-608f82629710?w=400&q=80'),
        _item('m19', 'r5', 'c11', 'Geprek Keju Mozarella', 'Geprek + lelehan keju mozarella', 23000,
            '${_img}photo-1562967914-608f82629710?w=400&q=80'),
      ]),
      MenuCategory(id: 'c12', name: 'Minuman', items: [
        _item('m20', 'r5', 'c12', 'Es Teh Jumbo', 'Teh manis ukuran jumbo', 6000,
            '${_img}photo-1556679343-c7306c1976bc?w=400&q=80'),
      ]),
    ],
    'r6': [
      MenuCategory(id: 'c13', name: 'Dessert', items: [
        _item('m21', 'r6', 'c13', 'Es Teler Spesial', 'Alpukat, kelapa, nangka, susu', 18000,
            '${_img}photo-1488900128323-21503983a07e?w=400&q=80'),
        _item('m22', 'r6', 'c13', 'Es Campur', 'Cincau, cendol, kelapa, sirup', 15000,
            '${_img}photo-1497034825429-c343d7c6a68f?w=400&q=80'),
      ]),
      MenuCategory(id: 'c14', name: 'Minuman', items: [
        _item('m23', 'r6', 'c14', 'Jus Alpukat', 'Alpukat segar + susu coklat', 16000,
            '${_img}photo-1623065422902-30a2d299bbe4?w=400&q=80'),
      ]),
    ],
  };

  static MenuItem _item(
    String id, String rid, String cid, String name, String desc, int price, String? img,
      {bool available = true}) {
    return MenuItem(
      id: id, restaurantId: rid, categoryId: cid,
      name: name, description: desc, price: price,
      imageUrl: img, isAvailable: available,
    );
  }

  // ── Alamat tersimpan ──────────────────────────────────────────────────────
  static const List<Address> addresses = [
    Address(
      id: 'a1', label: 'Rumah',
      address: 'Perumahan Taman Raya Blok C2 No.5, Batam Kota',
      latitude: 1.1304, longitude: 104.0532, isDefault: true,
    ),
    Address(
      id: 'a2', label: 'Kantor',
      address: 'Nagoya Hill Superblock, Lubuk Baja, Batam',
      latitude: 1.1456, longitude: 104.0089,
    ),
  ];

  // ── Validasi promo (mirror logika backend) ────────────────────────────────
  /// Mengembalikan PromoResult berdasarkan kode, subtotal, dan ongkir.
  static PromoResult validatePromo(String code, int subtotal, int deliveryFee) {
    final c = code.trim().toUpperCase();
    switch (c) {
      case 'HANGAT':
        if (subtotal < 30000) {
          return PromoResult.invalid('Minimum order Rp 30.000 untuk promo ini.');
        }
        return const PromoResult(
          valid: true, code: 'HANGAT', discount: 0, deliveryFeeOverride: 0,
          message: 'Gratis ongkir diterapkan!',
        );
      case 'DISKON20':
        if (subtotal < 25000) {
          return PromoResult.invalid('Minimum order Rp 25.000 untuk promo ini.');
        }
        final disc = (subtotal * 20 ~/ 100);
        return PromoResult(
          valid: true, code: 'DISKON20', discount: disc, message: 'Diskon 20% diterapkan!',
        );
      case 'POTONG5K':
        if (subtotal < 20000) {
          return PromoResult.invalid('Minimum order Rp 20.000 untuk promo ini.');
        }
        return const PromoResult(
          valid: true, code: 'POTONG5K', discount: 5000, message: 'Potongan Rp 5.000 diterapkan!',
        );
      default:
        return PromoResult.invalid('Kode promo "$code" tidak valid.');
    }
  }
}
