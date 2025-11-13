import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// بطاقة محسنة مع تأثيرات بصرية
class EnhancedCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final double? borderRadius;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;
  final bool enableHover;
  final LinearGradient? gradient;

  const EnhancedCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderRadius,
    this.boxShadow,
    this.onTap,
    this.enableHover = true,
    this.gradient,
  });

  @override
  State<EnhancedCard> createState() => _EnhancedCardState();
}

class _EnhancedCardState extends State<EnhancedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ?? const EdgeInsets.all(AppTheme.spacingSmall),
      child: MouseRegion(
        onEnter: widget.enableHover ? (_) => _onHover(true) : null,
        onExit: widget.enableHover ? (_) => _onHover(false) : null,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  decoration: widget.gradient != null
                      ? AppTheme.gradientDecoration(
                          gradient: widget.gradient!,
                          borderRadius: widget.borderRadius,
                          boxShadow: _isHovered
                              ? AppTheme.elevatedShadow
                              : widget.boxShadow ?? AppTheme.cardShadow,
                        )
                      : AppTheme.cardDecoration(
                          color: widget.color,
                          borderRadius: widget.borderRadius,
                          boxShadow: _isHovered
                              ? AppTheme.elevatedShadow
                              : widget.boxShadow ?? AppTheme.cardShadow,
                        ),
                  padding: widget.padding ??
                      const EdgeInsets.all(AppTheme.spacingMedium),
                  child: widget.child,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _onHover(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
    });
    if (isHovered) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }
}

/// زر محسن مع تأثيرات بصرية
class EnhancedButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isOutlined;
  final bool isLoading;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final LinearGradient? gradient;

  const EnhancedButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.isOutlined = false,
    this.isLoading = false,
    this.borderRadius,
    this.padding,
    this.gradient,
  });

  @override
  State<EnhancedButton> createState() => _EnhancedButtonState();
}

class _EnhancedButtonState extends State<EnhancedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.gradient != null) {
      return _buildGradientButton();
    }

    if (widget.isOutlined) {
      return _buildOutlinedButton();
    }

    return _buildElevatedButton();
  }

  Widget _buildElevatedButton() {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: ElevatedButton.icon(
            onPressed: widget.isLoading ? null : widget.onPressed,
            style: AppTheme.elevatedButtonStyle(
              backgroundColor: widget.backgroundColor,
              foregroundColor: widget.foregroundColor,
              borderRadius: widget.borderRadius,
              padding: widget.padding,
            ),
            icon: widget.isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : widget.icon != null
                    ? Icon(widget.icon)
                    : const SizedBox.shrink(),
            label: Text(widget.text),
          ),
        );
      },
    );
  }

  Widget _buildOutlinedButton() {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: OutlinedButton.icon(
            onPressed: widget.isLoading ? null : widget.onPressed,
            style: AppTheme.outlinedButtonStyle(
              borderColor: widget.backgroundColor,
              foregroundColor: widget.foregroundColor,
              borderRadius: widget.borderRadius,
              padding: widget.padding,
            ),
            icon: widget.isLoading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          widget.foregroundColor ?? AppTheme.primaryColor),
                    ),
                  )
                : widget.icon != null
                    ? Icon(widget.icon)
                    : const SizedBox.shrink(),
            label: Text(widget.text),
          ),
        );
      },
    );
  }

  Widget _buildGradientButton() {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            decoration: AppTheme.gradientDecoration(
              gradient: widget.gradient!,
              borderRadius: widget.borderRadius,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.isLoading ? null : widget.onPressed,
                onTapDown: (_) => _animationController.forward(),
                onTapUp: (_) => _animationController.reverse(),
                onTapCancel: () => _animationController.reverse(),
                borderRadius: BorderRadius.circular(
                    widget.borderRadius ?? AppTheme.radiusMedium),
                child: Container(
                  padding: widget.padding ??
                      const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingLarge,
                        vertical: AppTheme.spacingMedium,
                      ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.isLoading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      else if (widget.icon != null)
                        Icon(
                          widget.icon,
                          color: widget.foregroundColor ?? Colors.white,
                        ),
                      if ((widget.isLoading || widget.icon != null) &&
                          widget.text.isNotEmpty)
                        const SizedBox(width: AppTheme.spacingSmall),
                      if (widget.text.isNotEmpty)
                        Text(
                          widget.text,
                          style: AppTheme.buttonStyle.copyWith(
                            color: widget.foregroundColor ?? Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// حقل إدخال محسن
class EnhancedTextField extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconTap;
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final bool enabled;

  const EnhancedTextField({
    super.key,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconTap,
    this.controller,
    this.onChanged,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.enabled = true,
  });

  @override
  State<EnhancedTextField> createState() => _EnhancedTextFieldState();
}

class _EnhancedTextFieldState extends State<EnhancedTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Focus(
            onFocusChange: (hasFocus) {
              setState(() {
                _isFocused = hasFocus;
              });
              if (hasFocus) {
                _animationController.forward();
              } else {
                _animationController.reverse();
              }
            },
            child: TextFormField(
              controller: widget.controller,
              onChanged: widget.onChanged,
              validator: widget.validator,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              maxLines: widget.maxLines,
              enabled: widget.enabled,
              decoration: AppTheme.inputDecoration(
                labelText: widget.labelText,
                hintText: widget.hintText,
                prefixIcon: widget.prefixIcon != null
                    ? Icon(
                        widget.prefixIcon,
                        color: _isFocused
                            ? AppTheme.primaryColor
                            : AppTheme.textSecondaryColor,
                      )
                    : null,
                suffixIcon: widget.suffixIcon != null
                    ? IconButton(
                        icon: Icon(
                          widget.suffixIcon,
                          color: _isFocused
                              ? AppTheme.primaryColor
                              : AppTheme.textSecondaryColor,
                        ),
                        onPressed: widget.onSuffixIconTap,
                      )
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// شريط تحميل محسن
class EnhancedProgressIndicator extends StatelessWidget {
  final double? value;
  final Color? backgroundColor;
  final Color? valueColor;
  final double height;
  final String? label;

  const EnhancedProgressIndicator({
    super.key,
    this.value,
    this.backgroundColor,
    this.valueColor,
    this.height = 8.0,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: AppTheme.labelStyle),
          const SizedBox(height: AppTheme.spacingSmall),
        ],
        Container(
          height: height,
          decoration: BoxDecoration(
            color: backgroundColor ?? AppTheme.dividerColor,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(height / 2),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                valueColor ?? AppTheme.primaryColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// بطاقة إحصائية محسنة
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final VoidCallback? onTap;
  final LinearGradient? gradient;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
    this.onTap,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return EnhancedCard(
      onTap: onTap,
      gradient: gradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingSmall),
                decoration: BoxDecoration(
                  color: gradient != null
                      ? Colors.white.withValues(alpha: 0.2)
                      : color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: Icon(
                  icon,
                  color: gradient != null ? Colors.white : color,
                  size: 24,
                ),
              ),
              const Spacer(),
              if (onTap != null)
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: gradient != null
                      ? Colors.white.withValues(alpha: 0.7)
                      : AppTheme.textSecondaryColor,
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMedium),
          Text(
            value,
            style: AppTheme.displayMediumStyle.copyWith(
              color:
                  gradient != null ? Colors.white : AppTheme.textPrimaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXSmall),
          Text(
            title,
            style: AppTheme.bodyStyle.copyWith(
              color: gradient != null
                  ? Colors.white.withValues(alpha: 0.9)
                  : AppTheme.textSecondaryColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppTheme.spacingXSmall),
            Text(
              subtitle!,
              style: AppTheme.captionStyle.copyWith(
                color: gradient != null
                    ? Colors.white.withValues(alpha: 0.7)
                    : AppTheme.textHintColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// شريط تطبيق محسن
class EnhancedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final Color? backgroundColor;
  final LinearGradient? gradient;
  final double elevation;

  const EnhancedAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.backgroundColor,
    this.gradient,
    this.elevation = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: gradient != null
          ? BoxDecoration(gradient: gradient)
          : BoxDecoration(color: backgroundColor ?? AppTheme.primaryColor),
      child: AppBar(
        title: Text(
          title,
          style: AppTheme.headingStyle.copyWith(color: Colors.white),
        ),
        centerTitle: centerTitle,
        backgroundColor: Colors.transparent,
        elevation: elevation,
        leading: leading,
        actions: actions,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
