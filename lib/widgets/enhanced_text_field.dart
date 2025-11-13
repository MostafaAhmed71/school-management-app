import 'package:flutter/material.dart';

/// حقل نص محسن للتعامل مع الكيبورد والتمرير
class EnhancedTextField extends StatefulWidget {
  final String? initialValue;
  final String? labelText;
  final String? hintText;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final int? minLines;
  final bool enabled;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final EdgeInsets? contentPadding;
  final bool autoFocus;
  final FocusNode? focusNode;
  final TextEditingController? controller;

  const EnhancedTextField({
    super.key,
    this.initialValue,
    this.labelText,
    this.hintText,
    this.onChanged,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
    this.prefixIcon,
    this.suffixIcon,
    this.contentPadding,
    this.autoFocus = false,
    this.focusNode,
    this.controller,
  });

  @override
  State<EnhancedTextField> createState() => _EnhancedTextFieldState();
}

class _EnhancedTextFieldState extends State<EnhancedTextField> {
  late FocusNode _focusNode;
  late TextEditingController _controller;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller = widget.controller ?? TextEditingController(text: widget.initialValue);
    
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });

    if (_focusNode.hasFocus) {
      // التمرير التلقائي عند التركيز
      _scrollToField();
    }
  }

  void _scrollToField() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _focusNode.hasFocus) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: Theme.of(context).primaryColor.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: TextFormField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: widget.autoFocus,
        enabled: widget.enabled,
        keyboardType: widget.keyboardType ?? TextInputType.text,
        textInputAction: widget.textInputAction ?? TextInputAction.done,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText,
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.suffixIcon,
          contentPadding: widget.contentPadding ??
              const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: Theme.of(context).primaryColor,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Colors.red,
              width: 1,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Colors.red,
              width: 2,
            ),
          ),
          filled: true,
          fillColor: _isFocused
              ? Theme.of(context).primaryColor.withOpacity(0.05)
              : Colors.grey.shade50,
          // إضافة مؤشر بصري للحقل النشط
          labelStyle: TextStyle(
            color: _isFocused
                ? Theme.of(context).primaryColor
                : Colors.grey.shade600,
            fontWeight: _isFocused ? FontWeight.w500 : FontWeight.normal,
          ),
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 14,
          ),
        ),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.normal,
        ),
        // التمرير التلقائي أثناء الكتابة
        scrollPadding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 100,
        ),
        onChanged: widget.onChanged,
        validator: widget.validator,
        onTap: () {
          // التأكد من التمرير عند النقر
          _scrollToField();
        },
      ),
    );
  }
}

/// حقل نص محسن خاص بموضوع الدرس
class LessonTopicField extends StatelessWidget {
  final String? initialValue;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool enabled;
  final FocusNode? focusNode;
  final TextEditingController? controller;

  const LessonTopicField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.focusNode,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return EnhancedTextField(
      initialValue: initialValue,
      controller: controller,
      focusNode: focusNode,
      labelText: 'موضوع الدرس',
      hintText: 'اكتب موضوع الدرس هنا...',
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      maxLines: 3, // السماح بثلاثة أسطر
      minLines: 1,
      enabled: enabled,
      prefixIcon: const Icon(Icons.topic),
      onChanged: onChanged,
      validator: validator ??
          (value) {
            if (value == null || value.trim().isEmpty) {
              return 'يرجى إدخال موضوع الدرس';
            }
            if (value.trim().length < 3) {
              return 'موضوع الدرس يجب أن يكون 3 أحرف على الأقل';
            }
            return null;
          },
    );
  }
}

/// حقل نص محسن للملاحظات
class NotesField extends StatelessWidget {
  final String? initialValue;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool enabled;
  final FocusNode? focusNode;
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;

  const NotesField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.focusNode,
    this.controller,
    this.labelText,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return EnhancedTextField(
      initialValue: initialValue,
      controller: controller,
      focusNode: focusNode,
      labelText: labelText ?? 'ملاحظات',
      hintText: hintText ?? 'اكتب ملاحظاتك هنا...',
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      maxLines: 4,
      minLines: 2,
      enabled: enabled,
      prefixIcon: const Icon(Icons.note),
      onChanged: onChanged,
      validator: validator,
    );
  }
}

/// مساعد لإنشاء حقول نص محسنة
class EnhancedTextFieldHelper {
  /// إنشاء حقل نص بسيط محسن
  static Widget createSimpleField({
    required String labelText,
    String? hintText,
    String? initialValue,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    IconData? prefixIcon,
    bool enabled = true,
    FocusNode? focusNode,
    TextEditingController? controller,
  }) {
    return EnhancedTextField(
      initialValue: initialValue,
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      hintText: hintText,
      keyboardType: keyboardType,
      enabled: enabled,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
      onChanged: onChanged,
      validator: validator,
    );
  }

  /// إنشاء حقل نص متعدد الأسطر
  static Widget createMultilineField({
    required String labelText,
    String? hintText,
    String? initialValue,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    int maxLines = 3,
    int minLines = 1,
    IconData? prefixIcon,
    bool enabled = true,
    FocusNode? focusNode,
    TextEditingController? controller,
  }) {
    return EnhancedTextField(
      initialValue: initialValue,
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      hintText: hintText,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      maxLines: maxLines,
      minLines: minLines,
      enabled: enabled,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
      onChanged: onChanged,
      validator: validator,
    );
  }
}
