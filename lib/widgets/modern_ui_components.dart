import 'package:flutter/material.dart';
import '../utils/design_system.dart';

/// بطاقة حديثة مع تصميم Material Design 3
class ModernCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool elevated;
  final Color? backgroundColor;
  final LinearGradient? gradient;

  const ModernCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.elevated = false,
    this.backgroundColor,
    this.gradient,
  });

  @override
  State<ModernCard> createState() => _ModernCardState();
}

class _ModernCardState extends State<ModernCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _elevationAnimation = Tween<double>(
      begin: widget.elevated ? 3.0 : 1.0,
      end: widget.elevated ? 6.0 : 2.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ?? const EdgeInsets.all(DesignSystem.space8),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Material(
              elevation: _elevationAnimation.value,
              borderRadius: BorderRadius.circular(DesignSystem.radius16),
              shadowColor: DesignSystem.shadow.withValues(alpha: 0.1),
              child: Container(
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  color: widget.gradient == null
                      ? (widget.backgroundColor ?? DesignSystem.surface)
                      : null,
                  borderRadius: BorderRadius.circular(DesignSystem.radius16),
                ),
                child: InkWell(
                  onTap: widget.onTap,
                  onTapDown: (_) => _controller.forward(),
                  onTapUp: (_) => _controller.reverse(),
                  onTapCancel: () => _controller.reverse(),
                  borderRadius: BorderRadius.circular(DesignSystem.radius16),
                  child: Container(
                    padding: widget.padding ??
                        const EdgeInsets.all(DesignSystem.space16),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// زر حديث مع تأثيرات متقدمة
class ModernButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final LinearGradient? gradient;
  final Size? size;

  const ModernButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isOutlined = false,
    this.backgroundColor,
    this.foregroundColor,
    this.gradient,
    this.size,
  });

  @override
  State<ModernButton> createState() => _ModernButtonState();
}

class _ModernButtonState extends State<ModernButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            height: widget.size?.height ?? DesignSystem.buttonHeightLarge,
            width: widget.size?.width,
            decoration: widget.gradient != null
                ? BoxDecoration(
                    gradient: widget.gradient,
                    borderRadius: BorderRadius.circular(DesignSystem.radius12),
                    boxShadow:
                        widget.isOutlined ? null : DesignSystem.elevation2,
                  )
                : null,
            child: widget.isOutlined
                ? _buildOutlinedButton()
                : _buildFilledButton(),
          ),
        );
      },
    );
  }

  Widget _buildFilledButton() {
    return ElevatedButton.icon(
      onPressed: widget.isLoading ? null : widget.onPressed,
      onLongPress: () {
        _controller.forward().then((_) => _controller.reverse());
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: widget.gradient == null
            ? (widget.backgroundColor ?? DesignSystem.primary)
            : Colors.transparent,
        foregroundColor: widget.foregroundColor ?? DesignSystem.onPrimary,
        elevation: widget.gradient != null ? 0 : 2,
        shadowColor: DesignSystem.primary.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius12),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignSystem.space24,
          vertical: DesignSystem.space12,
        ),
      ),
      icon: _buildIcon(),
      label: Text(
        widget.text,
        style: DesignSystem.labelLarge.copyWith(
          color: widget.foregroundColor ?? DesignSystem.onPrimary,
        ),
      ),
    );
  }

  Widget _buildOutlinedButton() {
    return OutlinedButton.icon(
      onPressed: widget.isLoading ? null : widget.onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: widget.foregroundColor ?? DesignSystem.primary,
        side: BorderSide(
          color: widget.backgroundColor ?? DesignSystem.primary,
          width: 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radius12),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DesignSystem.space24,
          vertical: DesignSystem.space12,
        ),
      ),
      icon: _buildIcon(),
      label: Text(
        widget.text,
        style: DesignSystem.labelLarge.copyWith(
          color: widget.foregroundColor ?? DesignSystem.primary,
        ),
      ),
    );
  }

  Widget _buildIcon() {
    if (widget.isLoading) {
      return SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            widget.isOutlined
                ? (widget.foregroundColor ?? DesignSystem.primary)
                : (widget.foregroundColor ?? DesignSystem.onPrimary),
          ),
        ),
      );
    }

    if (widget.icon != null) {
      return Icon(widget.icon);
    }

    return const SizedBox.shrink();
  }
}

/// حقل إدخال حديث
class ModernTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconTap;
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLines;

  const ModernTextField({
    super.key,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconTap,
    this.controller,
    this.onChanged,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
  });

  @override
  State<ModernTextField> createState() => _ModernTextFieldState();
}

class _ModernTextFieldState extends State<ModernTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _borderColorAnimation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _borderColorAnimation = ColorTween(
      begin: DesignSystem.outline,
      end: DesignSystem.primary,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Focus(
          onFocusChange: (hasFocus) {
            setState(() {
              _isFocused = hasFocus;
            });
            if (hasFocus) {
              _controller.forward();
            } else {
              _controller.reverse();
            }
          },
          child: TextFormField(
            controller: widget.controller,
            onChanged: widget.onChanged,
            validator: widget.validator,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            maxLines: widget.maxLines,
            style: DesignSystem.bodyLarge.copyWith(
              color: DesignSystem.onSurface,
            ),
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
              prefixIcon: widget.prefixIcon != null
                  ? Icon(
                      widget.prefixIcon,
                      color: _isFocused
                          ? DesignSystem.primary
                          : DesignSystem.onSurfaceVariant,
                    )
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? IconButton(
                      icon: Icon(
                        widget.suffixIcon,
                        color: _isFocused
                            ? DesignSystem.primary
                            : DesignSystem.onSurfaceVariant,
                      ),
                      onPressed: widget.onSuffixIconTap,
                    )
                  : null,
              filled: true,
              fillColor: DesignSystem.surfaceVariant.withValues(alpha: 0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignSystem.radius12),
                borderSide: BorderSide(
                  color: _borderColorAnimation.value ?? DesignSystem.outline,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignSystem.radius12),
                borderSide: const BorderSide(
                  color: DesignSystem.outline,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignSystem.radius12),
                borderSide: const BorderSide(
                  color: DesignSystem.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignSystem.radius12),
                borderSide: const BorderSide(
                  color: DesignSystem.error,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DesignSystem.space16,
                vertical: DesignSystem.space16,
              ),
              labelStyle: DesignSystem.bodyMedium.copyWith(
                color: _isFocused
                    ? DesignSystem.primary
                    : DesignSystem.onSurfaceVariant,
              ),
              hintStyle: DesignSystem.bodyMedium.copyWith(
                color: DesignSystem.onSurfaceVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// شريط تطبيق حديث مع تأثيرات متقدمة
class ModernAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final LinearGradient? gradient;
  final Color? backgroundColor;
  final double elevation;
  final bool showBackButton;

  const ModernAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.gradient,
    this.backgroundColor,
    this.elevation = 0,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        color:
            gradient == null ? (backgroundColor ?? DesignSystem.primary) : null,
        boxShadow: elevation > 0 ? DesignSystem.elevation2 : null,
      ),
      child: AppBar(
        title: Text(
          title,
          style: DesignSystem.headlineLarge.copyWith(
            color: DesignSystem.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: centerTitle,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: leading ??
            (showBackButton && Navigator.canPop(context)
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded),
                    onPressed: () => Navigator.pop(context),
                    color: DesignSystem.onPrimary,
                  )
                : null),
        actions: actions?.map((action) {
          if (action is IconButton) {
            return IconButton(
              icon: action.icon,
              onPressed: action.onPressed,
              color: DesignSystem.onPrimary,
              tooltip: action.tooltip,
            );
          }
          return action;
        }).toList(),
        iconTheme: const IconThemeData(color: DesignSystem.onPrimary),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// بطاقة إحصائية حديثة
class ModernStatCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? color;
  final LinearGradient? gradient;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const ModernStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.color,
    this.gradient,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  State<ModernStatCard> createState() => _ModernStatCardState();
}

class _ModernStatCardState extends State<ModernStatCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _controller.forward(),
      onExit: (_) => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: ModernCard(
              onTap: widget.onTap,
              gradient: widget.gradient,
              backgroundColor: widget.color?.withValues(alpha: 0.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Transform.rotate(
                        angle: _rotationAnimation.value,
                        child: Container(
                          padding: const EdgeInsets.all(DesignSystem.space12),
                          decoration: BoxDecoration(
                            color: widget.gradient != null
                                ? DesignSystem.onPrimary.withValues(alpha: 0.2)
                                : (widget.color ?? DesignSystem.primary)
                                    .withValues(alpha: 0.2),
                            borderRadius:
                                BorderRadius.circular(DesignSystem.radius12),
                          ),
                          child: Icon(
                            widget.icon,
                            color: widget.gradient != null
                                ? DesignSystem.onPrimary
                                : (widget.color ?? DesignSystem.primary),
                            size: DesignSystem.iconLarge,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (widget.trailing != null) widget.trailing!,
                      if (widget.onTap != null)
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: widget.gradient != null
                              ? DesignSystem.onPrimary.withValues(alpha: 0.7)
                              : DesignSystem.onSurfaceVariant,
                        ),
                    ],
                  ),
                  const SizedBox(height: DesignSystem.space16),
                  Text(
                    widget.value,
                    style: DesignSystem.displayLarge.copyWith(
                      color: widget.gradient != null
                          ? DesignSystem.onPrimary
                          : DesignSystem.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: DesignSystem.space4),
                  Text(
                    widget.title,
                    style: DesignSystem.bodyLarge.copyWith(
                      color: widget.gradient != null
                          ? DesignSystem.onPrimary.withValues(alpha: 0.9)
                          : DesignSystem.onSurfaceVariant,
                    ),
                  ),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: DesignSystem.space4),
                    Text(
                      widget.subtitle!,
                      style: DesignSystem.bodyMedium.copyWith(
                        color: widget.gradient != null
                            ? DesignSystem.onPrimary.withValues(alpha: 0.7)
                            : DesignSystem.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// شريط تحميل حديث مع انيميشن
class ModernProgressIndicator extends StatefulWidget {
  final double? value;
  final Color? backgroundColor;
  final Color? valueColor;
  final LinearGradient? gradient;
  final double height;
  final String? label;
  final bool animated;

  const ModernProgressIndicator({
    super.key,
    this.value,
    this.backgroundColor,
    this.valueColor,
    this.gradient,
    this.height = 8.0,
    this.label,
    this.animated = true,
  });

  @override
  State<ModernProgressIndicator> createState() =>
      _ModernProgressIndicatorState();
}

class _ModernProgressIndicatorState extends State<ModernProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: widget.value ?? 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.animated) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: DesignSystem.labelLarge.copyWith(
              color: DesignSystem.onSurface,
            ),
          ),
          const SizedBox(height: DesignSystem.space8),
        ],
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? DesignSystem.surfaceVariant,
            borderRadius: BorderRadius.circular(widget.height / 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.height / 2),
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: widget.animated ? _animation.value : widget.value,
                  backgroundColor: Colors.transparent,
                  valueColor: widget.gradient != null
                      ? null
                      : AlwaysStoppedAnimation<Color>(
                          widget.valueColor ?? DesignSystem.primary,
                        ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
