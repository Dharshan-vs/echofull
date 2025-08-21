import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../themes/tokens.dart';
import 'glass_card.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool glass;
  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.glass = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppTokens>();
    final btn = ElevatedButton.icon(
      onPressed: loading ? null : onPressed,
      icon: icon != null ? Icon(icon, size: 20) : const SizedBox.shrink(),
      label: loading
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: glass ? Colors.white.withValues(alpha: 0.18) : AppTheme.primary,
        foregroundColor: glass ? AppTheme.primary : Colors.white,
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(tokens?.radius16 ?? 16)),
        elevation: glass ? (tokens?.elevation0 ?? 0) : (tokens?.elevation2 ?? 2),
        padding: EdgeInsets.symmetric(
          vertical: tokens?.space16 ?? 16,
          horizontal: tokens?.space24 ?? 24,
        ),
      ),
    );
    return glass ? GlassCard(padding: EdgeInsets.zero, child: btn) : btn;
  }
} 