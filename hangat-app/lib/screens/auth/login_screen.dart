import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';

/// Format nomor HP Indonesia: strip +62/0, tambah spasi tiap 4 digit
/// Contoh: 081234567890 → 812 3456 7890
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    String digits = next.text.replaceAll(RegExp(r'\D'), '');
    // Hapus leading 0 atau 62
    if (digits.startsWith('62')) digits = digits.substring(2);
    if (digits.startsWith('0')) digits = digits.substring(1);
    // Max 12 digit setelah strip
    if (digits.length > 12) digits = digits.substring(0, 12);

    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 3 || i == 7) buf.write(' ');
      buf.write(digits[i]);
    }
    final formatted = buf.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _focusNode = FocusNode();
  bool _loading = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() => _focused = _focusNode.hasFocus));
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _canSubmit => _phoneCtrl.text.replaceAll(' ', '').length >= 9;

  void _sendOtp() {
    if (!_canSubmit || _loading) return;
    HapticFeedback.mediumImpact();
    setState(() => _loading = true);
    // TODO: Firebase Phone Auth OTP
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _loading = false);
        context.go('/home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HangatColors.background,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                // Logo
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: HangatColors.primarySoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.local_fire_department_rounded, color: HangatColors.primary, size: 32),
                ),
                const SizedBox(height: 24),
                Text('Masuk ke Hangat', style: HangatTextStyles.h1),
                const SizedBox(height: 8),
                Text(
                  'Masukkan nomor HP untuk menerima kode verifikasi.',
                  style: HangatTextStyles.bodyLgMuted,
                ),
                const SizedBox(height: 32),

                // Phone input dengan country code prefix
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: HangatColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _focused ? HangatColors.primary : HangatColors.border,
                      width: _focused ? 2 : 1,
                    ),
                    boxShadow: _focused
                        ? [BoxShadow(color: HangatColors.primary.withAlpha(30), blurRadius: 8, spreadRadius: 0)]
                        : [],
                  ),
                  child: Row(
                    children: [
                      // Country code
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: const BoxDecoration(
                          border: Border(right: BorderSide(color: HangatColors.border)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('🇮🇩', style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 6),
                            Text('+62', style: HangatTextStyles.label),
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: HangatColors.textMuted),
                          ],
                        ),
                      ),
                      // Input field
                      Expanded(
                        child: TextField(
                          controller: _phoneCtrl,
                          focusNode: _focusNode,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [_PhoneFormatter()],
                          style: HangatTextStyles.bodyLg,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _sendOtp(),
                          decoration: InputDecoration(
                            hintText: '812 3456 7890',
                            hintStyle: HangatTextStyles.bodyLgMuted,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          ),
                        ),
                      ),
                      // Clear button
                      if (_phoneCtrl.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _phoneCtrl.clear();
                            setState(() {});
                          },
                          child: const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: Icon(Icons.cancel_rounded, size: 18, color: HangatColors.textMuted),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Contoh: 812 3456 7890 (tanpa awalan 0)',
                  style: HangatTextStyles.caption,
                ),
                const SizedBox(height: 24),

                // CTA
                AnimatedOpacity(
                  opacity: _canSubmit ? 1.0 : 0.55,
                  duration: const Duration(milliseconds: 200),
                  child: ElevatedButton(
                    onPressed: _loading ? null : _sendOtp,
                    child: _loading
                        ? const SizedBox(
                            width: 22, height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text('Kirim Kode OTP'),
                  ),
                ),

                const Spacer(),
                Center(
                  child: Text(
                    'Dengan masuk, kamu menyetujui Syarat & Ketentuan\nserta Kebijakan Privasi Hangat.',
                    style: HangatTextStyles.caption,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
