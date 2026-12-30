import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared dark-green notification bell icon placed at the top-right of every
/// Admin section screen. Tapping slides down the Fleet Notifications top sheet.
class AdminNotificationBellButton extends StatefulWidget {
  const AdminNotificationBellButton({super.key});

  @override
  State<AdminNotificationBellButton> createState() =>
      _AdminNotificationBellButtonState();
}

class _AdminNotificationBellButtonState
    extends State<AdminNotificationBellButton> {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  late final List<_AdminAlertItem> _alerts = [
    _AdminAlertItem(
      id: 'alt-1',
      title: 'VC-105 • Extended Idling',
      subtitle: 'Tea Factory Access • Idling for 14 mins',
      timeAgo: '4m ago',
      icon: Icons.hourglass_bottom_rounded,
      iconBg: const Color(0xFFFEF3DC),
      iconColor: const Color(0xFFB45309),
      isRead: false,
    ),
    _AdminAlertItem(
      id: 'alt-2',
      title: 'VC-401 • Signal Lost',
      subtitle: 'Kadugannawa Pass • Offline • Last fuel 78%',
      timeAgo: '12m ago',
      icon: Icons.wifi_off_rounded,
      iconBg: const Color(0xFFFEF3DC),
      iconColor: const Color(0xFFB45309),
      isRead: false,
    ),
    _AdminAlertItem(
      id: 'alt-3',
      title: 'New User Pending Approval',
      subtitle: 'Saman Perera requested Estate Manager access',
      timeAgo: '28m ago',
      icon: Icons.person_add_alt_1_rounded,
      iconBg: const Color(0xFFEFF3F6),
      iconColor: const Color(0xFF334155),
      isRead: false,
      actionLabel: 'Review',
    ),
    _AdminAlertItem(
      id: 'alt-4',
      title: 'WP-2081 • Fuel Fill Logged',
      subtitle: '42.0 L recorded at Factory Fuel Bay',
      timeAgo: '1h ago',
      icon: Icons.local_gas_station_rounded,
      iconBg: const Color(0xFFE6F4EA),
      iconColor: const Color(0xFF0A4A25),
      isRead: true,
    ),
  ];

  int get _unreadCount => _alerts.where((a) => !a.isRead).length;

  void _markAllRead(VoidCallback refreshSheet) {
    if (_unreadCount == 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      for (final alert in _alerts) {
        alert.isRead = true;
      }
    });
    refreshSheet();
  }

  void _handleAlertTap(
    BuildContext dialogContext,
    _AdminAlertItem alert,
    VoidCallback refreshSheet,
  ) {
    HapticFeedback.selectionClick();
    if (!alert.isRead) {
      setState(() => alert.isRead = true);
      refreshSheet();
    }
    Navigator.of(dialogContext).pop();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            alert.actionLabel != null
                ? 'Reviewing Estate Manager access request for Saman Perera.'
                : '${alert.title} — ${alert.subtitle}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF0A4A25),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openNotificationsTopSheet() {
    HapticFeedback.selectionClick();
    var dragAccumulator = 0.0;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Notifications',
      barrierColor: Colors.black.withValues(alpha: 0.30),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (dialogContext, _, _) {
        final media = MediaQuery.of(dialogContext);
        final topSafe = media.padding.top;
        final maxListHeight = media.size.height * 0.65;

        return Align(
          alignment: Alignment.topCenter,
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: StatefulBuilder(
                builder: (sheetContext, setSheetState) {
                  void refresh() {
                    if (sheetContext.mounted) {
                      setSheetState(() {});
                    }
                  }

                  final unreadCount = _unreadCount;

                  return Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x1F052010),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top SafeArea + Header Bar (48dp touch targets)
                        Padding(
                          padding: EdgeInsets.fromLTRB(18, topSafe + 8, 8, 6),
                          child: Row(
                            children: [
                              Text(
                                'Notifications',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0A4A25),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              if (unreadCount > 0) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE6F4EA),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '$unreadCount',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF0A4A25),
                                      fontFeatures: _tabular,
                                    ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              ConstrainedBox(
                                constraints: const BoxConstraints(minHeight: 48),
                                child: TextButton(
                                  onPressed: unreadCount > 0
                                      ? () => _markAllRead(refresh)
                                      : null,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    foregroundColor: const Color(0xFF0A4A25),
                                    disabledForegroundColor:
                                        const Color(0xFF9BA8A0),
                                  ),
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 200),
                                    opacity: unreadCount > 0 ? 1.0 : 0.55,
                                    child: Text(
                                      'Mark all read',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              Tooltip(
                                message: 'Close',
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => Navigator.of(dialogContext).pop(),
                                  child: const SizedBox(
                                    width: 48,
                                    height: 48,
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 20,
                                      color: Color(0xFF3E5346),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFE5EFE8),
                        ),

                        // Scrollable Flat-Row Notification List (max 65% viewport height)
                        ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: maxListHeight),
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: const BouncingScrollPhysics(
                              parent: ClampingScrollPhysics(),
                            ),
                            itemCount: _alerts.length,
                            separatorBuilder: (_, _) => const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFE5EFE8),
                            ),
                            itemBuilder: (context, index) {
                              final alert = _alerts[index];
                              return _NotificationFlatRow(
                                alert: alert,
                                onTap: () => _handleAlertTap(
                                  dialogContext,
                                  alert,
                                  refresh,
                                ),
                              );
                            },
                          ),
                        ),

                        // Swipe-up-to-dismiss Drag Handle
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onVerticalDragStart: (_) => dragAccumulator = 0.0,
                          onVerticalDragUpdate: (details) {
                            dragAccumulator += details.delta.dy;
                            if (dragAccumulator < -28) {
                              Navigator.of(dialogContext).pop();
                            }
                          },
                          onVerticalDragEnd: (details) {
                            if ((details.primaryVelocity ?? 0) < -300) {
                              Navigator.of(dialogContext).pop();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: Container(
                                width: 42,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFC4D1C8),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(
            opacity: curved,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = _unreadCount > 0;
    return Tooltip(
      message: 'Notifications',
      child: InkResponse(
        onTap: _openNotificationsTopSheet,
        radius: 24,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  size: 25,
                  color: Color(0xFF0A4A25),
                ),
                if (hasUnread)
                  Positioned(
                    right: 1,
                    top: 1,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5C400),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFEEF6F0),
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationFlatRow extends StatelessWidget {
  const _NotificationFlatRow({
    required this.alert,
    required this.onTap,
  });

  final _AdminAlertItem alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnread = !alert.isRead;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          color: isUnread ? const Color(0xFFF4FAF6) : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: alert.iconBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  alert.icon,
                  size: 18,
                  color: alert.iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        if (isUnread) ...[
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 6, bottom: 1),
                            decoration: const BoxDecoration(
                              color: Color(0xFF0A4A25),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                        Expanded(
                          child: Text(
                            alert.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight:
                                  isUnread ? FontWeight.w700 : FontWeight.w500,
                              color: const Color(0xFF102418),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          alert.timeAgo,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B7B72),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            alert.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF55655C),
                              height: 1.35,
                            ),
                          ),
                        ),
                        if (alert.actionLabel != null) ...[
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F4EA),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: const Color(0xFFC2E2CB),
                              ),
                            ),
                            child: Text(
                              alert.actionLabel!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0A4A25),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminAlertItem {
  _AdminAlertItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.isRead,
    this.actionLabel,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timeAgo;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  bool isRead;
  final String? actionLabel;
}
