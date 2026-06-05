const R = 6371; // radius bumi (km)

/** Hitung jarak dua koordinat dalam km (Haversine formula). */
export function haversineKm(
  lat1: number, lng1: number,
  lat2: number, lng2: number,
): number {
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

function toRad(deg: number) {
  return (deg * Math.PI) / 180;
}

/**
 * Hitung ongkir flat-rate berdasarkan jarak (sesuai PRD):
 * 0–2 km = Rp 5.000 | 2–5 km = Rp 10.000 | >5 km = Rp 15.000
 */
export function deliveryFee(distanceKm: number): number {
  if (distanceKm <= 2) return 5_000;
  if (distanceKm <= 5) return 10_000;
  return 15_000;
}
