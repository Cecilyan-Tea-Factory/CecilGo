import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Crisp vector Sri Lankan flag (22x15) rendered via CustomPaint so it never
/// falls back to missing-glyph boxes on any platform.
class SriLankaFlag extends StatelessWidget {
  const SriLankaFlag({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: const CustomPaint(
        size: Size(22, 15),
        painter: _SriLankaFlagPainter(),
      ),
    );
  }
}

class _SriLankaFlagPainter extends CustomPainter {
  const _SriLankaFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFBE29),
    );

    const pad = 1.4;
    final innerW = w - (pad * 2);
    final innerH = h - (pad * 2);

    final stripeW = innerW * 0.14;
    canvas.drawRect(
      Rect.fromLTWH(pad, pad, stripeW, innerH),
      Paint()..color = const Color(0xFF00534E),
    );
    canvas.drawRect(
      Rect.fromLTWH(pad + stripeW, pad, stripeW, innerH),
      Paint()..color = const Color(0xFFEB7400),
    );

    final maroonX = pad + (stripeW * 2) + 1.0;
    final maroonW = (w - pad) - maroonX;
    canvas.drawRect(
      Rect.fromLTWH(maroonX, pad, maroonW, innerH),
      Paint()..color = const Color(0xFF8D153A),
    );

    final gold = Paint()..color = const Color(0xFFFFBE29);
    final cx = maroonX + (maroonW * 0.52);
    final cy = pad + (innerH * 0.52);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: maroonW * 0.42,
        height: innerH * 0.36,
      ),
      gold,
    );
    canvas.drawCircle(
      Offset(cx - maroonW * 0.14, cy - innerH * 0.22),
      1.3,
      gold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Mobile Number pill input matching the exact visual styling of the
/// Registered Mobile Number field inside `_ForgotPasswordPopup`.
class SriLankaMobileField extends StatelessWidget {
  const SriLankaMobileField({
    super.key,
    required this.controller,
    this.focusNode,
    this.label = 'Mobile Number',
    this.requirementLabel = 'REQUIRED',
    this.isValid = false,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String requirementLabel;
  final bool isValid;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF14211A),
                  ),
                ),
              ),
              if (requirementLabel.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  requirementLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF4F5D55),
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => focusNode?.requestFocus(),
          child: Container(
            height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: hasError
                ? Border.all(
                    color: const Color(0xFFD92626),
                    width: 1.2,
                  )
                : Border.all(
                    color: const Color(0xFFE1E9E3),
                    width: 1.0,
                  ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x100E3B20),
                blurRadius: 16,
                offset: Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              const Icon(
                Icons.phone_android_rounded,
                color: Color(0xFF0F4A27),
                size: 18,
              ),
              const SizedBox(width: 8),
              const SriLankaFlag(),
              const SizedBox(width: 6),
              Text(
                '+94',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF14211A),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 17,
                color: Color(0xFF4F5D55),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF14211A),
                  ),
                  decoration: InputDecoration(
                    hintText: '77 123 4567',
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF7D8882),
                    ),
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
              if (isValid) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF157A3D),
                  size: 20,
                ),
              ],
            ],
          ),
        ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              errorText!,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFD92626),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
