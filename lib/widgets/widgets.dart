import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';

// ── Stat Card ────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  final String? change;
  final bool changePositive;
  final Color iconBg;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.change,
    this.changePositive = true,
    this.iconBg = const Color(0xFFF1F5F9),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(11)),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppText.playfair(size: 22, weight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(label, style: AppText.dmSans(size: 12, color: AppColors.muted)),
                if (change != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    change!,
                    style: AppText.dmSans(
                      size: 11,
                      weight: FontWeight.w600,
                      color: changePositive ? AppColors.green : AppColors.red,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status Badge ─────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const StatusBadge({super.key, required this.label, required this.bg, required this.fg});

  factory StatusBadge.fromStatus(String status) {
    switch (status) {
      case 'Pending':         return StatusBadge(label: status, bg: const Color(0xFFFFFBEB), fg: AppColors.amber);
      case 'Processing':      return StatusBadge(label: status, bg: const Color(0xFFF0F9FF), fg: AppColors.sky);
      case 'Ready':           return StatusBadge(label: status, bg: const Color(0xFFECFDF5), fg: AppColors.green);
      case 'Released':        return StatusBadge(label: status, bg: const Color(0xFFEFF6FF), fg: AppColors.navy3);
      case 'Rejected':        return StatusBadge(label: status, bg: const Color(0xFFFEF2F2), fg: AppColors.red);
      case 'Active':          return StatusBadge(label: status, bg: const Color(0xFFECFDF5), fg: AppColors.green);
      case 'Suspended':       return StatusBadge(label: status, bg: const Color(0xFFFEF2F2), fg: AppColors.red);
      case 'Resolved':        return StatusBadge(label: status, bg: const Color(0xFFECFDF5), fg: AppColors.green);
      case 'Under Review':    return StatusBadge(label: status, bg: const Color(0xFFF0F9FF), fg: AppColors.sky);
      case 'Admin':           return StatusBadge(label: status, bg: const Color(0xFFFEF2F2), fg: AppColors.red);
      case 'Official':        return StatusBadge(label: status, bg: const Color(0xFFE0F2FE), fg: AppColors.sky);
      case 'Resident':        return StatusBadge(label: status, bg: const Color(0xFFECFDF5), fg: AppColors.green);
      default:                return StatusBadge(label: status, bg: const Color(0xFFF1F5F9), fg: AppColors.muted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: fg.withValues(alpha: .7), shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(label, style: AppText.dmSans(size: 11, weight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? linkLabel;
  final VoidCallback? onLink;

  const SectionHeader({super.key, required this.title, this.linkLabel, this.onLink});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppText.playfair(size: 14))),
        if (linkLabel != null)
          GestureDetector(
            onTap: onLink,
            child: Text(linkLabel!, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: AppColors.gold)),
          ),
      ],
    );
  }
}

// ── Card Container ────────────────────────────────────────────
class CardContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const CardContainer({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: child,
    );
  }
}

// ── Avatar Circle ────────────────────────────────────────────
class AvatarCircle extends StatelessWidget {
  final String initials;
  final Color bg;
  final double size;
  final double fontSize;

  const AvatarCircle({
    super.key,
    required this.initials,
    required this.bg,
    this.size = 32,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Center(
        child: Text(
          initials.isNotEmpty ? initials[0].toUpperCase() : '?',
          style: AppText.dmSans(size: fontSize, weight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }
}

// ── Announcement Item ────────────────────────────────────────
class AnnouncementTile extends StatelessWidget {
  final String title;
  final String meta;
  final Color dotColor;
  final String? badgeStatus;

  const AnnouncementTile({
    super.key,
    required this.title,
    required this.meta,
    required this.dotColor,
    this.badgeStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(width: 10, height: 10, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.dmSans(size: 13, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(meta, style: AppText.dmSans(size: 11, color: AppColors.muted)),
              ],
            ),
          ),
          if (badgeStatus != null) StatusBadge.fromStatus(badgeStatus!),
        ],
      ),
    );
  }
}

// ── Primary Button ────────────────────────────────────────────
class PrimaryBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final bool small;

  const PrimaryBtn({super.key, required this.label, this.onTap, this.color, this.small = false});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.navy,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20, vertical: small ? 8 : 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: AppText.dmSans(size: small ? 12 : 13, weight: FontWeight.w600, color: Colors.white),
      ),
      child: Text(label),
    );
  }
}

class OutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool small;

  const OutlineBtn({super.key, required this.label, this.onTap, this.small = false});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.border, width: 1.5),
        padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20, vertical: small ? 8 : 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: AppText.dmSans(size: small ? 12 : 13, weight: FontWeight.w600, color: AppColors.ink)),
    );
  }
}

// ── Gold Button ───────────────────────────────────────────────
class GoldBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool small;

  const GoldBtn({super.key, required this.label, this.onTap, this.small = false});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold2,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20, vertical: small ? 8 : 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: AppText.dmSans(size: small ? 12 : 13, weight: FontWeight.w600, color: Colors.white)),
    );
  }
}

// ── Form Field Wrapper ────────────────────────────────────────
class FormFieldGroup extends StatelessWidget {
  final String label;
  final Widget child;

  const FormFieldGroup({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: AppColors.ink)),
        const SizedBox(height: 6),
        child,
        const SizedBox(height: 14),
      ],
    );
  }
}

// ── Page Header ───────────────────────────────────────────────
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const PageHeader({super.key, required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.playfair(size: 20)),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(subtitle!, style: AppText.dmSans(size: 13, color: AppColors.muted)),
                ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

// ── Date Format Helper ────────────────────────────────────────
String fmtDate(DateTime d) => DateFormat('MMM d, y').format(d);
String fmtDateShort(DateTime d) => DateFormat('MMM d').format(d);

// ── Snackbar Helper ───────────────────────────────────────────
void showToast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: AppText.dmSans(size: 13, color: Colors.white)),
      backgroundColor: error ? AppColors.red : AppColors.navy,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      duration: const Duration(seconds: 3),
    ),
  );
}

// ── Loading Overlay ───────────────────────────────────────────
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  const LoadingOverlay({super.key, required this.isLoading, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black26,
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}

// ── Empty State ───────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String icon;
  final String message;
  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(message, style: AppText.dmSans(size: 14, color: AppColors.muted)),
        ],
      ),
    );
  }
}
