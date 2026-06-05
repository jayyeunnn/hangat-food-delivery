# Hangat — Design System (MASTER)

> Source of truth desain untuk **Hangat** — food delivery app.
> Tagline: *"Makanan favorit, tiba selagi hangat"*. Target: urban young adult 18–32, kota tier-2.
> Berlaku untuk **Customer App (Flutter)** dan **Restaurant Dashboard (Next.js 14)**.

---

## 1. Arah Estetik

| Platform | Style | Catatan |
|---|---|---|
| **Mobile (Flutter)** | Warm Flat + Soft Cards + Micro-interactions, sentuhan Claymorphism ringan di CTA & menu card | Hangat, appetizing, friendly. Foto makanan jadi elemen utama. |
| **Dashboard (Next.js)** | Flat + Minimal, data-focused | Netral dominan, warna hanya untuk status order & angka penting. |

**Prinsip:**
- Food photography is king — kartu menu/restoran pakai foto besar, rounded.
- Warna primary dipakai hemat (CTA, highlight), bukan membanjiri layar.
- Micro-interaction 50–100ms + haptic di mobile untuk tap utama.
- Aksesibilitas: kontras teks ≥ 4.5:1, touch target ≥ 44×44px.

---

## 2. Color Tokens — "Hangat Orange"

| Token | Hex | Penggunaan |
|---|---|---|
| `primary` | `#EA580C` | CTA utama, brand, highlight aktif |
| `primaryDark` | `#C2410C` | Pressed state, teks di atas surface terang |
| `primarySoft` | `#FFEDD5` | Background chip/badge primary, selected state |
| `accent` | `#F59E0B` | Aksen amber/gold, rating bintang, promo |
| `success` | `#16A34A` | Status DELIVERED, toko buka, pembayaran PAID |
| `warning` | `#F59E0B` | Status PREPARING/menunggu |
| `danger` | `#DC2626` | Cancel, error, toko tutup, payment FAILED |
| `info` | `#0EA5E9` | Status tracking/dalam perjalanan |
| `background` | `#FFF7ED` | Background utama (warm cream) |
| `surface` | `#FFFFFF` | Card, sheet, input |
| `surfaceAlt` | `#FAFAF9` | Background section sekunder |
| `text` | `#1C1917` | Teks utama (warm near-black) |
| `textMuted` | `#78716C` | Teks sekunder, hint, caption |
| `border` | `#E7E5E4` | Garis & divider |

**Status Order → Warna:**
`PENDING` = textMuted · `CONFIRMED` = info · `PREPARING` = warning · `PICKED_UP` = info · `DELIVERED` = success · `CANCELLED` = danger

---

## 3. Typography (pairing: Outfit + Work Sans)

- **Heading:** Outfit — weight 600 (semibold) & 700 (bold)
- **Body:** Work Sans — weight 400 & 500
- Body min **16px** di mobile, line-height **1.5**, line-length 65–75 char.

| Token | Size / LH / Weight | Font |
|---|---|---|
| `displayLg` | 32 / 40 / 700 | Outfit |
| `h1` | 28 / 36 / 700 | Outfit |
| `h2` | 24 / 32 / 600 | Outfit |
| `h3` | 20 / 28 / 600 | Outfit |
| `titleMd` | 18 / 26 / 600 | Outfit |
| `bodyLg` | 16 / 24 / 400 | Work Sans |
| `bodyMd` | 14 / 20 / 400 | Work Sans |
| `label` | 14 / 20 / 500 | Work Sans |
| `caption` | 12 / 16 / 400 | Work Sans |

Google Fonts:
```
https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&family=Work+Sans:wght@300;400;500;600;700&display=swap
```

---

## 4. Shape, Spacing & Elevation

- **Radius:** sm `8` · md `12` · lg `16` (card) · xl `20` (sheet/CTA) · full `999` (chip/avatar)
- **Spacing scale (4-base):** 4, 8, 12, 16, 20, 24, 32, 48
- **Elevation (mobile, soft shadow):**
  - card: `0 2px 8px rgba(28,25,23,0.06)`
  - sheet/modal: `0 -4px 24px rgba(28,25,23,0.10)`
  - CTA (clay-soft): `0 4px 12px rgba(234,88,12,0.25)`
- **Motion:** micro 80ms · default 200ms · sheet 280ms. Curve `cubic-bezier(0.34,1.56,0.64,1)` untuk soft bounce CTA. Hormati `prefers-reduced-motion`.

---

## 5. Token Map — Flutter (`lib/app/theme/colors.dart`)

```dart
import 'package:flutter/material.dart';

class HangatColors {
  static const primary     = Color(0xFFEA580C);
  static const primaryDark = Color(0xFFC2410C);
  static const primarySoft = Color(0xFFFFEDD5);
  static const accent      = Color(0xFFF59E0B);
  static const success     = Color(0xFF16A34A);
  static const warning     = Color(0xFFF59E0B);
  static const danger      = Color(0xFFDC2626);
  static const info        = Color(0xFF0EA5E9);
  static const background  = Color(0xFFFFF7ED);
  static const surface     = Color(0xFFFFFFFF);
  static const surfaceAlt  = Color(0xFFFAFAF9);
  static const text        = Color(0xFF1C1917);
  static const textMuted   = Color(0xFF78716C);
  static const border      = Color(0xFFE7E5E4);
}
```

> `text_styles.dart` pakai `google_fonts` → `GoogleFonts.outfit(...)` untuk heading, `GoogleFonts.workSans(...)` untuk body, dengan size/weight dari tabel §3.

---

## 6. Token Map — Tailwind (Dashboard `tailwind.config.ts`)

```ts
theme: {
  extend: {
    colors: {
      primary:   { DEFAULT: '#EA580C', dark: '#C2410C', soft: '#FFEDD5' },
      accent:    '#F59E0B',
      success:   '#16A34A',
      warning:   '#F59E0B',
      danger:    '#DC2626',
      info:      '#0EA5E9',
      background: '#FFF7ED',
      surface:   '#FFFFFF',
      'surface-alt': '#FAFAF9',
      ink:       '#1C1917',
      muted:     '#78716C',
      'line':    '#E7E5E4',
    },
    fontFamily: {
      heading: ['Outfit', 'sans-serif'],
      body:    ['Work Sans', 'sans-serif'],
    },
    borderRadius: { sm: '8px', md: '12px', lg: '16px', xl: '20px' },
  },
}
```

---

## 7. Anti-patterns (jangan dilakukan)

- ❌ Emoji sebagai ikon → pakai SVG (Lucide / Heroicons).
- ❌ Gradient primary tanpa cek kontras teks.
- ❌ Hover/tap pakai `scale` yang menggeser layout → pakai transisi warna/shadow.
- ❌ Banjir warna primary di seluruh layar.
- ❌ Body text < 16px di mobile, atau warna `textMuted` untuk teks panjang.
- ❌ Touch target < 44px.
