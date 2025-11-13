import 'package:flutter/material.dart';
import '../utils/unified_design_system.dart';

/// AppBar مخصص محسّن مع تحكم أفضل على التأثيرات البصرية
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final Color backgroundColor;
  final Color foregroundColor;
  final double elevation;
  final VoidCallback? onLeadingPressed;
  final bool showLeading;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.backgroundColor = const Color(0xFF124586),
    this.foregroundColor = Colors.white,
    this.elevation = 0,
    this.onLeadingPressed,
    this.showLeading = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        boxShadow: elevation > 0 ? UnifiedDesignSystem.shadowMedium : null,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: UnifiedDesignSystem.paddingM,
            vertical: UnifiedDesignSystem.paddingS,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Leading Widget
              if (showLeading)
                SizedBox(
                  width: 48,
                  height: 48,
                  child: leading ??
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onLeadingPressed ??
                              () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(
                            UnifiedDesignSystem.radiusS,
                          ),
                          splashColor: foregroundColor.withValues(alpha: 0.2),
                          highlightColor: foregroundColor.withValues(alpha: 0.1),
                          child: Icon(
                            Icons.arrow_back,
                            color: foregroundColor,
                            size: UnifiedDesignSystem.iconSizeM,
                          ),
                        ),
                      ),
                )
              else
                const SizedBox(width: 48),

              // Title
              Expanded(
                child: Text(
                  title,
                  textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                  style: TextStyle(
                    fontSize: UnifiedDesignSystem.fontSizeXL,
                    fontWeight: FontWeight.w600,
                    color: foregroundColor,
                    fontFamily: 'Cairo',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Actions
              if (actions != null && actions!.isNotEmpty)
                SizedBox(
                  width: 48 * actions!.length.toDouble(),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: actions!
                        .map(
                          (action) => SizedBox(
                            width: 48,
                            height: 48,
                            child: action,
                          ),
                        )
                        .toList(),
                  ),
                )
              else
                const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64);
}

/// أيقونة AppBar محسّنة مع تحكم على الـ ripple effect
class AppBarIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;
  final double size;
  final String? tooltip;
  final bool showRipple;

  const AppBarIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color,
    this.size = UnifiedDesignSystem.iconSizeM,
    this.tooltip,
    this.showRipple = true,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Colors.white;

    if (!showRipple) {
      return GestureDetector(
        onTap: onPressed,
        child: Tooltip(
          message: tooltip ?? '',
          child: Icon(
            icon,
            color: iconColor,
            size: size,
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(UnifiedDesignSystem.radiusS),
        splashColor: iconColor.withValues(alpha: 0.2),
        highlightColor: iconColor.withValues(alpha: 0.1),
        child: Tooltip(
          message: tooltip ?? '',
          child: Icon(
            icon,
            color: iconColor,
            size: size,
          ),
        ),
      ),
    );
  }
}

/// قائمة منسدلة محسّنة للـ AppBar
class AppBarPopupMenu extends StatelessWidget {
  final List<PopupMenuEntry<String>> items;
  final ValueChanged<String> onSelected;
  final Color? iconColor;
  final double iconSize;

  const AppBarPopupMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.iconColor,
    this.iconSize = UnifiedDesignSystem.iconSizeM,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: PopupMenuButton<String>(
        onSelected: onSelected,
        splashRadius: 24,
        itemBuilder: (BuildContext context) => items,
        child: Icon(
          Icons.more_vert,
          color: iconColor ?? Colors.white,
          size: iconSize,
        ),
      ),
    );
  }
}

