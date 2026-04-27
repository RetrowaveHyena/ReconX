import 'package:flutter/material.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/holo/holo_panel.dart';

/// Mono caption row that sits above a [HoloField], matching the
/// `[diamond LABEL ............ hint]` strip from holo.jsx:462.
///
/// [hint] is right-aligned at faint dim and is typically used for
/// affordances like "6-digit" next to a TOTP field.
class HoloFieldLabel extends StatelessWidget {
  const HoloFieldLabel({
    super.key,
    required this.label,
    this.hint,
    this.color = HoloColors.cyan,
  });

  final String label;
  final String? hint;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontFamily: HoloType.monoFamily,
      fontSize: 9,
      letterSpacing: HoloType.ls25,
      color: color,
      fontWeight: FontWeight.w600,
    );
    return Row(
      children: [
        Text('${HoloGlyphs.diamondOutline} $label', style: labelStyle),
        if (hint != null) ...[
          const Spacer(),
          Text(
            hint!,
            style: const TextStyle(
              fontFamily: HoloType.monoFamily,
              fontSize: 9,
              letterSpacing: HoloType.ls1,
              color: HoloColors.faint,
            ),
          ),
        ],
      ],
    );
  }
}

/// Single-line text input that lives inside a [HoloPanel].
///
/// Mirrors the chamfered glass entry rows on the auth screen
/// (holo.jsx:466 to 470). The panel handles fill, border, and clip;
/// the inner [TextField] is stripped of its own decoration so only the
/// mono input style and the cyan caret remain.
///
/// Either pass a [controller] or watch [onChanged]. [obscureText] is
/// the standard password mask. The default chamfer is
/// [HoloChamfer.opposite] at 8px to match the auth form; pass a
/// different [chamfer] for one-off layouts.
class HoloField extends StatelessWidget {
  const HoloField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.obscureText = false,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.autofocus = false,
    this.enabled = true,
    this.chamfer = const HoloChamfer.opposite(),
    this.padding =
        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool autofocus;
  final bool enabled;
  final HoloChamfer chamfer;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return HoloPanel(
      chamfer: chamfer,
      padding: padding,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onEditingComplete: onEditingComplete,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        autofocus: autofocus,
        enabled: enabled,
        cursorColor: HoloColors.cyan,
        style: const TextStyle(
          fontFamily: HoloType.monoFamily,
          fontSize: 14,
          color: HoloColors.text,
        ),
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          filled: false,
          fillColor: Colors.transparent,
          hintText: hintText,
          hintStyle: const TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 14,
            color: HoloColors.dim,
          ),
        ),
      ),
    );
  }
}
