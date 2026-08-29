import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A single tab item descriptor for [AppNavBar].
class AppNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Clean iOS-style bottom nav bar.
///
/// White background, no pill/indicator. Selected tab has a larger, colored icon
/// with a bold label. Unselected tabs show a smaller grey icon + muted label.
/// Tab switch has a smooth spring scale animation.
class AppNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final List<AppNavItem> items;
  final Color? accentColor;

  const AppNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.items,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? Theme.of(context).colorScheme.primary;
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFEEEFF3), width: 1),
        ),
      ),
      padding: EdgeInsets.only(bottom: bottom),
      child: SizedBox(
        height: 64,
        child: Row(
          children: List.generate(items.length, (i) {
            return Expanded(
              child: _NavItem(
                icon: items[i].icon,
                selectedIcon: items[i].selectedIcon,
                label: items[i].label,
                selected: i == selectedIndex,
                accentColor: accent,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap(i);
                },
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _iconSize;
  late Animation<double> _labelOpacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _iconSize = Tween<double>(begin: 22, end: 27).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
    _labelOpacity = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    if (widget.selected) _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(_NavItem old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected) {
      _ctrl.forward(from: 0);
    } else if (!widget.selected && old.selected) {
      _ctrl.reverse();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final isSelected = widget.selected;
          final accent = widget.accentColor;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon — size animates up when selected
              Icon(
                isSelected ? widget.selectedIcon : widget.icon,
                size: _iconSize.value,
                color: isSelected ? accent : const Color(0xFFB0B7C3),
              ),
              const SizedBox(height: 4),
              // Label — fades in and bolds when selected
              Opacity(
                opacity: _labelOpacity.value,
                child: Text(
                  widget.label,
                  style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                      color: isSelected ? accent : const Color(0xFFB0B7C3),
                      letterSpacing: 0.1),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ────────────────────────────────────────────────────
// Gradient App Bar
// ────────────────────────────────────────────────────

/// A gradient AppBar with dark theme, styled for each workspace.
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  final List<Color> gradientColors;
  final PreferredSizeWidget? bottom;

  const GradientAppBar({
    super.key,
    required this.title,
    required this.gradientColors,
    this.actions,
    this.bottom,
  });

  factory GradientAppBar.parent({
    required Widget title,
    List<Widget>? actions,
    PreferredSizeWidget? bottom,
  }) =>
      GradientAppBar(
        title: title,
        actions: actions,
        bottom: bottom,
        gradientColors: const [
          Color(0xFF8B0000),
          Color(0xFFC4141B),
          Color(0xFFE83A3A)
        ],
      );

  factory GradientAppBar.teacher({
    required Widget title,
    List<Widget>? actions,
    PreferredSizeWidget? bottom,
  }) =>
      GradientAppBar(
        title: title,
        actions: actions,
        bottom: bottom,
        gradientColors: const [
          Color(0xFF2563EB),
          Color(0xFF3B82F6),
          Color(0xFF60A5FA)
        ],
      );

  factory GradientAppBar.leadership({
    required Widget title,
    List<Widget>? actions,
    PreferredSizeWidget? bottom,
  }) =>
      GradientAppBar(
        title: title,
        actions: actions,
        bottom: bottom,
        gradientColors: const [
          Color(0xFF070F22),
          Color(0xFF101828),
          Color(0xFF1C2E4A)
        ],
      );

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        padding: EdgeInsets.only(top: statusBarHeight),
        height: preferredSize.height + statusBarHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: kToolbarHeight,
              child: Row(
                children: [
                  const SizedBox(width: 20),
                  Expanded(
                    child: DefaultTextStyle(
                      style: TextStyleHelper.instance.title18BoldPlusJakartaSans.copyWith(color: Colors.white, letterSpacing: 0.5),
                      child: title,
                    ),
                  ),
                  if (actions != null)
                    ...actions!.map((w) => IconTheme(
                          data: const IconThemeData(color: Colors.white),
                          child: w,
                        )),
                  const SizedBox(width: 4),
                ],
              ),
            ),
            if (bottom != null) bottom!,
          ],
        ),
      ),
    );
  }
}

/// Preserved for backward compat — plain white bordered bar.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final PreferredSizeWidget? bottom;

  const AppTopBar({
    super.key,
    required this.title,
    this.actions,
    this.backgroundColor,
    this.bottom,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? Colors.white,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      titleSpacing: 20,
      title: title,
      actions: actions,
      bottom: bottom,
      shape: const Border(
        bottom: BorderSide(color: Color(0xFFF0F2F5), width: 1),
      ),
    );
  }
}
