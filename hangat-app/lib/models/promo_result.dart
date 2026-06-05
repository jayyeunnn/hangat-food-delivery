class PromoResult {
  const PromoResult({
    required this.valid,
    required this.code,
    required this.discount,
    this.deliveryFeeOverride,
    required this.message,
  });

  final bool valid;
  final String code;
  final int discount;
  /// null = ongkir tidak diubah; 0 = gratis ongkir.
  final int? deliveryFeeOverride;
  final String message;

  factory PromoResult.invalid(String message) =>
      PromoResult(valid: false, code: '', discount: 0, message: message);
}
