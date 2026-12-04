import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// The strip shown at the top of the store (also used as the preview here).
class AnnouncementBar extends StatelessWidget {
  const AnnouncementBar({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.oliveDark,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.campaign_rounded, size: 16, color: AppColors.gold),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ]),
        ),
      );
}
