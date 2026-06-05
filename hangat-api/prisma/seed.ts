import { PrismaClient, Role, PromoType } from '@prisma/client';

const prisma = new PrismaClient();

/**
 * Seed data dummy untuk Hangat (konteks Batam).
 * Idempotent: hapus data lama lalu isi ulang.
 * firebase_uid memakai prefix "seed_" — diganti UID asli saat auth jalan.
 */
async function main() {
  console.log('🌱 Menghapus data lama...');
  // Urutan hapus mengikuti dependency (child → parent).
  await prisma.review.deleteMany();
  await prisma.orderItem.deleteMany();
  await prisma.order.deleteMany();
  await prisma.menuItem.deleteMany();
  await prisma.menuCategory.deleteMany();
  await prisma.address.deleteMany();
  await prisma.restaurant.deleteMany();
  await prisma.promo.deleteMany();
  await prisma.user.deleteMany();

  console.log('👤 Membuat users...');
  const owner = await prisma.user.create({
    data: {
      firebase_uid: 'seed_owner_butini',
      name: 'Tini Suhartini',
      phone: '+6281100000001',
      email: 'butini@hangat.test',
      role: Role.RESTAURANT,
    },
  });

  const owner2 = await prisma.user.create({
    data: {
      firebase_uid: 'seed_owner_baksokumis',
      name: 'Slamet Riyadi',
      phone: '+6281100000002',
      email: 'baksokumis@hangat.test',
      role: Role.RESTAURANT,
    },
  });

  const customer = await prisma.user.create({
    data: {
      firebase_uid: 'seed_customer_andi',
      name: 'Andi Pratama',
      phone: '+6281200000001',
      email: 'andi@hangat.test',
      role: Role.CUSTOMER,
      addresses: {
        create: [
          {
            label: 'Rumah',
            address: 'Perumahan Taman Raya Blok C2 No.5, Batam Kota',
            latitude: 1.1304,
            longitude: 104.0532,
            is_default: true,
          },
          {
            label: 'Kantor',
            address: 'Nagoya Hill Superblock, Lubuk Baja, Batam',
            latitude: 1.1456,
            longitude: 104.0089,
            is_default: false,
          },
        ],
      },
    },
  });

  // Driver mock untuk auto-assign (MVP)
  await prisma.user.create({
    data: {
      firebase_uid: 'seed_driver_01',
      name: 'Budi Hartono',
      phone: '+6281300000001',
      role: Role.CUSTOMER, // driver app out-of-scope; pakai user biasa sbg placeholder
    },
  });

  console.log('🍽️  Membuat restoran + menu...');
  const butini = await prisma.restaurant.create({
    data: {
      owner_id: owner.id,
      name: 'Warung Bu Tini',
      description: 'Masakan rumahan khas Nusantara, dimasak fresh setiap hari.',
      image_url: null,
      address: 'Jl. Sudirman No.12, Batam Kota',
      latitude: 1.1289,
      longitude: 104.0512,
      is_open: true,
      rating: 4.8,
      total_reviews: 124,
      categories: {
        create: [
          { name: 'Nasi', sort_order: 1 },
          { name: 'Lauk', sort_order: 2 },
          { name: 'Minuman', sort_order: 3 },
        ],
      },
    },
    include: { categories: true },
  });

  const catNasi = butini.categories.find((c) => c.name === 'Nasi')!;
  const catLauk = butini.categories.find((c) => c.name === 'Lauk')!;
  const catMinum = butini.categories.find((c) => c.name === 'Minuman')!;

  await prisma.menuItem.createMany({
    data: [
      { restaurant_id: butini.id, category_id: catNasi.id, name: 'Nasi Goreng Spesial', description: 'Telur, ayam suwir, kerupuk, acar segar', price: 20000 },
      { restaurant_id: butini.id, category_id: catNasi.id, name: 'Nasi Ayam Geprek', description: 'Ayam geprek sambal bawang + nasi + lalapan', price: 18000 },
      { restaurant_id: butini.id, category_id: catLauk.id, name: 'Ayam Bakar Madu', description: 'Ayam bakar bumbu madu, setengah ekor', price: 25000 },
      { restaurant_id: butini.id, category_id: catLauk.id, name: 'Tempe Orek', description: 'Tempe orek manis pedas', price: 8000 },
      { restaurant_id: butini.id, category_id: catMinum.id, name: 'Es Teh Manis', description: 'Teh manis dingin segar', price: 5000 },
      { restaurant_id: butini.id, category_id: catMinum.id, name: 'Es Jeruk', description: 'Jeruk peras asli', price: 7000, is_available: false },
    ],
  });

  const baksoKumis = await prisma.restaurant.create({
    data: {
      owner_id: owner2.id,
      name: 'Bakso Pak Kumis',
      description: 'Bakso urat & mie ayam legendaris sejak 2005.',
      address: 'Komplek Ruko Penuin Center Blok A No.3, Batam',
      latitude: 1.1521,
      longitude: 104.0201,
      is_open: true,
      rating: 4.6,
      total_reviews: 88,
      categories: {
        create: [
          { name: 'Bakso', sort_order: 1 },
          { name: 'Mie', sort_order: 2 },
        ],
      },
    },
    include: { categories: true },
  });

  const catBakso = baksoKumis.categories.find((c) => c.name === 'Bakso')!;
  const catMie = baksoKumis.categories.find((c) => c.name === 'Mie')!;

  await prisma.menuItem.createMany({
    data: [
      { restaurant_id: baksoKumis.id, category_id: catBakso.id, name: 'Bakso Urat Jumbo', description: 'Bakso urat besar + bihun + sayur', price: 18000 },
      { restaurant_id: baksoKumis.id, category_id: catBakso.id, name: 'Bakso Campur', description: 'Bakso halus, urat, tahu, telur', price: 22000 },
      { restaurant_id: baksoKumis.id, category_id: catMie.id, name: 'Mie Ayam Bakso', description: 'Mie ayam + 3 bakso', price: 20000 },
      { restaurant_id: baksoKumis.id, category_id: catMie.id, name: 'Es Teh Tawar', description: 'Teh tawar dingin', price: 4000 },
    ],
  });

  console.log('🎟️  Membuat promo...');
  await prisma.promo.createMany({
    data: [
      { code: 'HANGAT', type: PromoType.FREE_DELIVERY, value: 0, min_order: 30000, max_uses: 1000, is_active: true },
      { code: 'DISKON20', type: PromoType.PERCENTAGE, value: 20, min_order: 25000, max_uses: 500, is_active: true },
      { code: 'POTONG5K', type: PromoType.FIXED, value: 5000, min_order: 20000, max_uses: 500, is_active: true },
    ],
  });

  const counts = {
    users: await prisma.user.count(),
    restaurants: await prisma.restaurant.count(),
    menuItems: await prisma.menuItem.count(),
    promos: await prisma.promo.count(),
    addresses: await prisma.address.count(),
  };
  console.log('✅ Seed selesai:', counts);
}

main()
  .catch((e) => {
    console.error('❌ Seed gagal:', e);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
