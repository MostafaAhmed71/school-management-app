import 'package:flutter/material.dart';
import '../services/week_calculation_service.dart';
import '../utils/week_validation_helper.dart';

/// ويدجت اختيار الأسبوع مع التحقق التلقائي
class WeekSelectorWidget extends StatefulWidget {
  final int? initialWeekNumber;
  final Function(int) onWeekSelected;
  final bool showWarnings;
  final bool showOnlyAvailable;
  final String? label;
  final String? hint;

  const WeekSelectorWidget({
    super.key,
    this.initialWeekNumber,
    required this.onWeekSelected,
    this.showWarnings = true,
    this.showOnlyAvailable = true,
    this.label,
    this.hint,
  });

  @override
  State<WeekSelectorWidget> createState() => _WeekSelectorWidgetState();
}

class _WeekSelectorWidgetState extends State<WeekSelectorWidget> {
  int? _selectedWeek;
  List<WeekOption> _availableWeeks = [];
  String? _warningMessage;

  @override
  void initState() {
    super.initState();
    _loadAvailableWeeks();
    _selectedWeek =
        widget.initialWeekNumber ?? WeekValidationHelper.getDefaultWeekNumber();
    _updateWarningMessage();
  }

  void _loadAvailableWeeks() {
    setState(() {
      _availableWeeks = WeekValidationHelper.getAvailableWeekOptions();
    });
  }

  void _updateWarningMessage() {
    if (widget.showWarnings && _selectedWeek != null) {
      setState(() {
        _warningMessage =
            WeekValidationHelper.getWeekWarningMessage(_selectedWeek!);
      });
    }
  }

  void _onWeekChanged(int? weekNumber) {
    if (weekNumber != null) {
      setState(() {
        _selectedWeek = weekNumber;
        _updateWarningMessage();
      });
      widget.onWeekSelected(weekNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // عنوان الحقل
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              widget.label!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),

        // قائمة اختيار الأسبوع
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonFormField<int>(
            initialValue: _selectedWeek,
            decoration: InputDecoration(
              hintText: widget.hint ?? 'اختر الأسبوع',
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            items: _buildDropdownItems(),
            onChanged: _onWeekChanged,
            validator: (value) {
              if (value == null) {
                return 'يرجى اختيار الأسبوع';
              }

              final validation =
                  WeekValidationHelper.validateWeekForCreation(value);
              if (!validation.isValid) {
                return validation.errorMessage;
              }

              return null;
            },
          ),
        ),

        // رسالة التحذير
        if (_warningMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                border: Border.all(color: Colors.orange.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange.shade600, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _warningMessage!,
                      style: TextStyle(
                        color: Colors.orange[700]!,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // معلومات إضافية عن الأسبوع المختار
        if (_selectedWeek != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: _buildWeekInfo(_selectedWeek!),
          ),
      ],
    );
  }

  List<DropdownMenuItem<int>> _buildDropdownItems() {
    return _availableWeeks.map((weekOption) {
      return DropdownMenuItem<int>(
        value: weekOption.weekNumber,
        child: Row(
          children: [
            // أيقونة حالة الأسبوع
            Icon(
              _getWeekStatusIcon(weekOption.weekInfo.status),
              color: _getWeekStatusColor(weekOption.weekInfo.status),
              size: 16,
            ),
            const SizedBox(width: 8),

            // نص الأسبوع
            Expanded(
              child: Text(
                weekOption.displayText,
                style: TextStyle(
                  fontWeight: weekOption.isRecommended
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: weekOption.isRecommended ? Colors.blue.shade700 : null,
                ),
              ),
            ),

            // علامة الأسبوع المُوصى به
            if (weekOption.isRecommended)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'مُوصى',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildWeekInfo(int weekNumber) {
    final weekInfo = WeekCalculationService.instance.getWeekInfo(weekNumber);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.blue.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue.shade600, size: 16),
              const SizedBox(width: 8),
              Text(
                'معلومات الأسبوع $weekNumber',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          _buildInfoRow('بداية الأسبوع:', _formatDate(weekInfo.startDate)),
          _buildInfoRow('نهاية الأسبوع:', _formatDate(weekInfo.endDate)),
          _buildInfoRow('الحالة:', _getStatusText(weekInfo.status)),

          // إمكانيات الإجراءات
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              if (weekInfo.canCreate)
                _buildActionChip('يمكن الإنشاء', Colors.green),
              if (weekInfo.canEdit)
                _buildActionChip('يمكن التعديل', Colors.blue),
              if (!weekInfo.canEdit && !weekInfo.canCreate)
                _buildActionChip('منتهي', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: Color.lerp(color, Colors.black, 0.3)!,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  IconData _getWeekStatusIcon(WeekStatus status) {
    switch (status) {
      case WeekStatus.ended:
        return Icons.check_circle;
      case WeekStatus.current:
        return Icons.schedule;
      case WeekStatus.upcoming:
        return Icons.upcoming;
    }
  }

  Color _getWeekStatusColor(WeekStatus status) {
    switch (status) {
      case WeekStatus.ended:
        return Colors.grey;
      case WeekStatus.current:
        return Colors.orange;
      case WeekStatus.upcoming:
        return Colors.green;
    }
  }

  String _getStatusText(WeekStatus status) {
    switch (status) {
      case WeekStatus.ended:
        return 'منتهي';
      case WeekStatus.current:
        return 'حالي';
      case WeekStatus.upcoming:
        return 'قادم';
    }
  }

  String _formatDate(DateTime date) {
    final weekdays = [
      '',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد'
    ];
    final months = [
      '',
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر'
    ];

    return '${weekdays[date.weekday]} ${date.day} ${months[date.month]}';
  }
}
