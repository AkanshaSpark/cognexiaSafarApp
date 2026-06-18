import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';

Future<void> showHolidayShareTripDialog({
  required BuildContext context,
  required String shareText,
  required String trackingLink,
  String recipientName = 'Holiday Ticket',
  String recipientRole = 'Trip',
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);

  Future<void> copyFallback(String message) async {
    await Clipboard.setData(ClipboardData(text: message));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Share details copied. You can paste them now.'),
        ),
      );
  }

  Future<void> launchOrCopy(Uri uri, String fallback) async {
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) await copyFallback(fallback);
    } catch (_) {
      await copyFallback(fallback);
    }
  }

  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.38),
    builder: (dialogContext) {
      final responsive = HolidayResponsiveUtils.of(dialogContext);
      final width = MediaQuery.sizeOf(dialogContext).width;
      final dialogWidth = width < 420 ? width - 32 : 360.0;

      Future<void> closeAndRun(Future<void> Function() action) async {
        Navigator.pop(dialogContext);
        await action();
      }

      return Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: responsive.horizontalPadding,
          vertical: responsive.scaled(18),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(responsive.scaled(14)),
        ),
        backgroundColor: Colors.white,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: dialogWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  responsive.scaled(18),
                  responsive.scaled(12),
                  responsive.scaled(10),
                  responsive.scaled(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'SHARE TRIP',
                        style: TextStyle(
                          color: const Color(0xFF111827),
                          fontSize: responsive.scaled(15),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF64748B),
                        backgroundColor: const Color(0xFFF1F5F9),
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.scaled(10),
                          vertical: responsive.scaled(6),
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(responsive.scaled(8)),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: responsive.scaled(11.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              _ShareTripOption(
                responsive: responsive,
                icon: Icons.chat_bubble_rounded,
                iconColor: const Color(0xFF25D366),
                label: 'WhatsApp',
                trailingTitle: recipientName,
                trailingSubtitle: recipientRole,
                selected: true,
                onTap: () => closeAndRun(
                  () => launchOrCopy(
                    Uri.parse(
                      'https://wa.me/?text=${Uri.encodeComponent(shareText)}',
                    ),
                    shareText,
                  ),
                ),
              ),
              _ShareTripOption(
                responsive: responsive,
                icon: Icons.chat_rounded,
                iconColor: const Color(0xFF4AA3F0),
                label: 'Messages',
                onTap: () => closeAndRun(
                  () => launchOrCopy(
                    Uri(
                      scheme: 'sms',
                      queryParameters: {'body': shareText},
                    ),
                    shareText,
                  ),
                ),
              ),
              _ShareTripOption(
                responsive: responsive,
                icon: Icons.mail_rounded,
                iconColor: HolidayAppTheme.primaryGold,
                label: 'Email',
                onTap: () => closeAndRun(
                  () => launchOrCopy(
                    Uri(
                      scheme: 'mailto',
                      queryParameters: {
                        'subject': 'Holiday trip details',
                        'body': shareText,
                      },
                    ),
                    shareText,
                  ),
                ),
              ),
              InkWell(
                onTap: () => closeAndRun(() => copyFallback(trackingLink)),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.scaled(18),
                    vertical: responsive.scaled(13),
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                  ),
                  child: Text(
                    'Share Tracking Link',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: HolidayAppTheme.primaryGoldDark,
                      fontSize: responsive.scaled(14),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ShareTripOption extends StatelessWidget {
  const _ShareTripOption({
    required this.responsive,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.trailingTitle,
    this.trailingSubtitle,
    this.selected = false,
  });

  final HolidayResponsiveUtils responsive;
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;
  final String? trailingTitle;
  final String? trailingSubtitle;
  final bool selected;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: responsive.scaled(18),
            vertical: responsive.scaled(10),
          ),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFFE5E7EB)),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: responsive.scaled(36),
                height: responsive.scaled(36),
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(responsive.scaled(8)),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: responsive.scaled(22),
                ),
              ),
              SizedBox(width: responsive.scaled(12)),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: const Color(0xFF111827),
                    fontSize: responsive.scaled(18),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (trailingTitle != null) ...[
                SizedBox(width: responsive.scaled(8)),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: responsive.scaled(96)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        trailingTitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF111827),
                          fontSize: responsive.scaled(12),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (trailingSubtitle != null)
                        Text(
                          '($trailingSubtitle)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF475569),
                            fontSize: responsive.scaled(11),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (selected) ...[
                SizedBox(width: responsive.scaled(8)),
                Icon(
                  Icons.check_rounded,
                  color: HolidayAppTheme.primaryGold,
                  size: responsive.scaled(22),
                ),
              ],
            ],
          ),
        ),
      );
}
