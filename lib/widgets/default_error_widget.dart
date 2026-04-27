import 'package:flutter/material.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/holo/holo_avatar.dart';
import 'package:recon/widgets/holo/holo_chip.dart';

/// Empty / error state. Centers a large dim hex over a mono caption and
/// optional body, with an optional retry chip below. Used by every
/// FutureBuilder boundary in the contacts/sessions/inventory/worlds tabs.
///
/// The `iconOverride` parameter from the prior Material implementation
/// has been retired: the hex now carries the visual weight that the
/// Material icon used to. Callers that previously passed an icon should
/// drop the parameter; the title or message should already convey the
/// nature of the empty state.
class DefaultErrorWidget extends StatelessWidget {
  const DefaultErrorWidget({
    this.title,
    this.message,
    this.onRetry,
    super.key,
  });

  final String? title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final caption = (title ?? 'NO SIGNAL').toUpperCase();
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Opacity(
              opacity: 0.5,
              child: HoloAvatar(label: '', hue: 195, size: 84, vr: true),
            ),
            const SizedBox(height: 22),
            Text(
              '${HoloGlyphs.diamondOutline}  $caption',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: 11,
                letterSpacing: HoloType.ls25,
                color: HoloColors.cyan,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: HoloType.bodyFamily,
                  fontSize: 13,
                  color: HoloColors.dim,
                  height: 1.4,
                ),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              HoloChip(
                label: '${HoloGlyphs.triangleRight} RETRY',
                color: HoloColors.cyan,
                onTap: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
