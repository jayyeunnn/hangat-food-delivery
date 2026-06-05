# Product

## Register

product

## Users

Urban young adults 18–32 tahun, kelas menengah, area Batam dan kota tier-2 Indonesia. Menggunakan app di sela aktivitas harian — saat lapar di kantor, mau makan siang tapi malas keluar, atau malam hari di rumah. Primary task: temukan makanan yang kelihatan enak → pesan → tracking pesanan. Secondary: re-order dari riwayat, cek status toko langganan.

## Product Purpose

Platform pemesanan makanan lokal yang menghubungkan pelanggan dengan warung/resto UMKM tanpa komisi tinggi. Hangat bukan aggregator besar — ini platform warung favorit yang terasa personal. Sukses = pengguna merasa lebih dekat dengan warung favoritnya, bukan lebih efisien dalam bertransaksi.

## Brand Personality

**Hangat · Lokal · Ramah** — terasa seperti app buatan orang lokal untuk orang lokal. Bukan korporat, bukan discount-hunter platform. Tone: akrab, pakai "kamu", tidak formal, tidak hype. Tagline: *"Makanan favorit, tiba selagi hangat"*.

## Anti-references

- **GoFood / GrabFood** — terlalu korporat, terlalu ramai, banyak banner promosi bertumpuk. Terasa kayak pusat perbelanjaan, bukan warung.
- **ShopeeFood** — warna merah agresif, fokus pada diskon/flash sale yang mendominasi. Kehilangan karakter food-nya.
- **Tokopedia / Shopee (app belanja umum)** — layout grid padat, terlalu banyak elemen berdesak di satu layar, terasa seperti supermarket digital.
- **McDonald's / KFC app** — terlalu chain-branded, tidak cocok untuk karakter UMKM lokal yang beragam.

## Design Principles

1. **Warung, bukan mall** — jaga breathing room. Whitespace adalah kepercayaan, bukan kekosongan. Tolak layout yang padat hanya karena bisa.
2. **Makanan yang bicara** — food photography > teks promosi. Kalau tidak ada foto, buat placeholder yang warm, bukan icon kosong.
3. **Kenal nama kamu** — personalisasi yang terasa natural: sapa dengan waktu hari, ingat alamat default, tampilkan toko langganan. Bukan personalisasi marketing.
4. **Lokal di setiap detail** — tone copy, nama tempat, format harga (Rp bukan $), estimasi waktu — semua mencerminkan konteks Indonesia tier-2, bukan Silicon Valley.
5. **Responsif, bukan sibuk** — setiap animasi ada tujuan state (feedback, transisi, loading). Tidak ada motion dekoratif yang bikin app terasa "fancy" tapi kosong.

## Accessibility & Inclusion

- Target WCAG AA minimum (contrast 4.5:1 normal text, 3:1 large text)
- Semua touch target minimum 44×44px
- Bahasa Indonesia sebagai bahasa utama, tidak ada i18n di MVP
- Respect `prefers-reduced-motion` — animasi jadi crossfade saja, tidak ada gerakan
- Loading states wajib untuk semua async action (hindari blank screen)
