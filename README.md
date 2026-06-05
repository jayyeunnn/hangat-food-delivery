<div align="center">

# 🔥 Hangat

**Makanan favorit, tiba selagi hangat.**

Food delivery app untuk warung & resto UMKM lokal — tanpa komisi tinggi.

![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.5-0175C2?logo=dart&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-Express_4-339933?logo=node.js&logoColor=white)
![Prisma](https://img.shields.io/badge/Prisma-5.22-2D3748?logo=prisma&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Supabase-4169E1?logo=postgresql&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-EA580C)

</div>

---

## Overview

**Hangat** adalah platform pemesanan makanan lokal yang menghubungkan pelanggan dengan warung/resto UMKM di kota tier-2 Indonesia (Batam). Berbeda dari aggregator besar, Hangat dirancang terasa personal — seperti app buatan orang lokal untuk orang lokal: hangat, ramah, dan dekat.

Proyek ini adalah **full-stack showcase**:
- 📱 **Customer App** — Flutter (iOS + Android)
- 🖥️ **REST API** — Node.js + Express + Prisma + PostgreSQL
- ⚡ **Real-time** — Socket.io untuk update status order
- 🎨 **Design System** — token warna & tipografi konsisten ([design-system/MASTER.md](design-system/MASTER.md))

> **Catatan:** Untuk demo portofolio, Customer App berjalan **standalone dengan mock data** (lihat `kUseMockData`), sehingga bisa dijalankan tanpa perlu menyalakan backend. Backend tetap disertakan sebagai showcase kemampuan full-stack.

---

## Demo

| Onboarding | Login | Home | Detail Resto | Detail Menu |
|:---:|:---:|:---:|:---:|:---:|
| ![](screenshots/01_onboarding.png) | ![](screenshots/02_login.png) | ![](screenshots/03_home.png) | ![](screenshots/04_restaurant.png) | ![](screenshots/05_menu_detail.png) |
| **Keranjang** | **Checkout** | **Tracking** | **Pesanan** | **Profil** |
| ![](screenshots/06_cart.png) | ![](screenshots/07_checkout.png) | ![](screenshots/08_tracking.png) | ![](screenshots/09_history.png) | ![](screenshots/10_profile.png) |

---

## Features

### 📱 Customer App (Flutter)
- **Onboarding & Login** — 3 slide onboarding, login via nomor HP (format +62, siap Firebase OTP)
- **Home & Discovery** — greeting time-based, search bar, promo banner carousel, filter kategori, daftar resto terdekat + jarak & ongkir
- **Search** — cari restoran & menu, dengan saran pencarian populer
- **Restaurant & Menu** — detail resto, menu per kategori, sheet detail menu (qty + catatan)
- **Cart** — keranjang single-restaurant, stepper qty, ringkasan harga real-time
- **Checkout** — pilih alamat, kode promo, metode pembayaran (COD/QRIS/Transfer)
- **Order Tracking** — status stepper real-time, info driver, ETA
- **History & Review** — riwayat (berlangsung/selesai), beri rating & ulasan, pesan lagi
- **Profile** — edit profil, kelola alamat, voucher

### 🖥️ Restaurant API (Node.js)
- **Auth** — Firebase ID token verification, role-based access (Customer/Restaurant)
- **Restaurants & Menu** — list dengan filter lokasi (Haversine), CRUD menu (owner)
- **Orders** — snapshot harga, kalkulasi ongkir, validasi promo, state machine status
- **Reviews & Promo** — submit review + auto-update rating, validasi kode promo
- **Real-time** — Socket.io rooms untuk `order:new` & `order:status_update`

---

## Tech Stack

| Layer | Teknologi |
|---|---|
| **Mobile** | Flutter 3.44, Dart 3.5, Riverpod 2.6, GoRouter 14, Dio 5.8, google_fonts, cached_network_image, shimmer |
| **Backend** | Node.js, Express 4.21, TypeScript 5.7, Socket.io 4.8, Zod |
| **Database** | PostgreSQL (Supabase) + Prisma ORM 5.22 |
| **Auth** | Firebase Auth (Phone OTP) + Firebase Admin |
| **Integrasi** | Midtrans (payment), Google Maps SDK, Supabase Storage, FCM |
| **Design** | Outfit + Work Sans, palette "Hangat Orange" `#EA580C` |

---

## Prerequisites

- **Flutter SDK** ≥ 3.5 ([install](https://docs.flutter.dev/get-started/install))
- **Node.js** ≥ 20 & npm
- **Android Studio / emulator** atau device fisik
- (Opsional, untuk backend) Akun **Supabase** / PostgreSQL

---

## Installation

### 1. Customer App (Flutter) — mode portofolio (mock data)

```bash
cd hangat-app
flutter pub get
flutter run
```

App langsung jalan dengan data dummy. Tidak perlu backend.

> Untuk menyambungkan ke backend nyata, set `kUseMockData = false` di
> `lib/providers/api_provider.dart`.

### 2. Backend API (opsional)

```bash
cd hangat-api
npm install
cp .env.example .env        # lalu isi DATABASE_URL dsb.
npx prisma migrate dev      # buat tabel
npm run db:seed             # isi data dummy
npm run dev                 # http://localhost:4000
```

---

## Environment Variables

### Backend (`hangat-api/.env`)
```
PORT=
NODE_ENV=
DATABASE_URL=            # Supabase pooler (6543, ?pgbouncer=true)
DIRECT_URL=              # Supabase direct (5432) untuk migrate
FIREBASE_PROJECT_ID=
FIREBASE_PRIVATE_KEY=
FIREBASE_CLIENT_EMAIL=
SUPABASE_URL=
SUPABASE_SERVICE_KEY=
MIDTRANS_SERVER_KEY=
MIDTRANS_CLIENT_KEY=
MIDTRANS_IS_PRODUCTION=
GOOGLE_MAPS_API_KEY=
CUSTOMER_APP_URL=
DASHBOARD_URL=
```

### Mobile (`hangat-app`)
Mode portofolio tidak butuh `.env`. Untuk backend nyata, atur `API_BASE_URL` via `--dart-define`.

---

## Project Structure

```
food-delivery/
├── hangat-app/              # Customer app (Flutter)
│   └── lib/
│       ├── app/             # theme, router, app root
│       ├── models/          # Restaurant, MenuItem, Order, Cart, ...
│       ├── providers/       # Riverpod (api, cart, orders, ...)
│       ├── screens/         # auth, home, restaurant, cart, checkout, ...
│       ├── services/        # ApiService + MockApiService
│       └── widgets/         # komponen reusable
├── hangat-api/              # REST API (Express + Prisma)
│   ├── src/
│   │   ├── controllers/     # auth, restaurant, menu, order, ...
│   │   ├── middleware/      # auth, role, validate, error
│   │   ├── routes/          # endpoint definitions
│   │   ├── services/        # socket, promo
│   │   └── lib/             # prisma, firebase-admin
│   └── prisma/              # schema + seed
├── design-system/           # MASTER.md (design tokens) + preview.html
└── screenshots/             # demo screenshots
```

---

## API Documentation

| Method | Endpoint | Deskripsi |
|---|---|---|
| `POST` | `/auth/verify` | Verifikasi Firebase ID token |
| `POST` | `/auth/register` | Lengkapi profil setelah OTP |
| `GET` | `/restaurants` | List resto (filter: lat, lng, category, search) |
| `GET` | `/restaurants/:id` | Detail restoran |
| `GET` | `/restaurants/:id/menu` | Menu per kategori |
| `POST` | `/orders` | Buat order (snapshot harga + ongkir + promo) |
| `GET` | `/orders` | List order customer |
| `PATCH` | `/orders/:id/status` | Update status (state machine) |
| `POST` | `/reviews` | Submit review |
| `POST` | `/promo/validate` | Validasi kode promo |

Real-time (Socket.io): `order:new` (ke resto), `order:status_update` (ke customer).

---

## License

[MIT](LICENSE) © 2026 Hangat
