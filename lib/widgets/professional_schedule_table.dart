import 'package:flutter/material.dart';
import '../models/teacher_schedule_model.dart';
import 'modern_ui_components.dart';

/// مكون جدول دراسي احترافي
class ProfessionalScheduleTable extends StatelessWidget {
  final Map<WeekDay, Map<int, ScheduleEntry>> schedule;
  final String title;
  final bool isEditable;
  final Function(WeekDay day, int period, ScheduleEntry? entry)? onCellTap;
  final Color primaryColor;
  final bool showEmptySlots;
  final double cellHeight;
  final bool isCompact;

  const ProfessionalScheduleTable({
    super.key,
    required this.schedule,
    required this.title,
    this.isEditable = false,
    this.onCellTap,
    this.primaryColor = const Color(0xFF124586),
    this.showEmptySlots = true,
    this.cellHeight = 50,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // عنوان الجدول
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor, primaryColor.withValues(alpha: 0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_view_week,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isEditable)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'قابل للتعديل',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // الجدول
          Flexible(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: _buildScheduleTable(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTable(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final tableWidth = screenWidth > 600 ? screenWidth - 32 : 700.0;

    return SizedBox(
      width: tableWidth,
      child: Table(
        border: TableBorder.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
        columnWidths: const {
          0: FixedColumnWidth(80),
          1: FlexColumnWidth(1.2),
          2: FlexColumnWidth(1.2),
          3: FlexColumnWidth(1.2),
          4: FlexColumnWidth(1.2),
          5: FlexColumnWidth(1.2),
        },
        children: [
          // رأس الجدول
          _buildTableHeader(),

          // صفوف الحصص
          ...List.generate(6, (periodIndex) {
            final periodNumber = periodIndex + 1;
            return _buildPeriodRow(context, periodNumber);
          }),
        ],
      ),
    );
  }

  TableRow _buildTableHeader() {
    return TableRow(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withValues(alpha: 0.1),
            primaryColor.withValues(alpha: 0.05),
          ],
        ),
      ),
      children: [
        _buildHeaderCell('الحصة'),
        _buildHeaderCell('الأحد'),
        _buildHeaderCell('الاثنين'),
        _buildHeaderCell('الثلاثاء'),
        _buildHeaderCell('الأربعاء'),
        _buildHeaderCell('الخميس'),
      ],
    );
  }

  Widget _buildHeaderCell(String text) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 8 : 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isCompact ? 12 : 14,
          color: primaryColor,
        ),
      ),
    );
  }

  TableRow _buildPeriodRow(BuildContext context, int periodNumber) {
    return TableRow(
      decoration: BoxDecoration(
        color: periodNumber % 2 == 0 ? Colors.grey[50] : Colors.white,
      ),
      children: [
        _buildPeriodNumberCell(periodNumber),
        ...WeekDay.values.map((day) {
          final entry = schedule[day]?[periodNumber];
          return _buildScheduleCell(context, day, periodNumber, entry);
        }),
      ],
    );
  }

  Widget _buildPeriodNumberCell(int periodNumber) {
    return Container(
      height: cellHeight,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.05),
        border: Border.all(color: primaryColor.withValues(alpha: 0.1)),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$periodNumber',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isCompact ? 14 : 16,
              color: primaryColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleCell(
    BuildContext context,
    WeekDay day,
    int periodNumber,
    ScheduleEntry? entry,
  ) {
    final hasContent = entry != null && entry.subject.isNotEmpty;

    return GestureDetector(
      onTap:
          isEditable ? () => onCellTap?.call(day, periodNumber, entry) : null,
      child: ClipRect(
        child: Container(
          height: cellHeight,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: hasContent
                ? primaryColor.withValues(alpha: 0.1)
                : (showEmptySlots ? Colors.grey[50] : Colors.white),
            border: Border.all(
              color: hasContent
                  ? primaryColor.withValues(alpha: 0.3)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: hasContent ? _buildContentCell(entry) : _buildEmptyCell(),
        ),
      ),
    );
  }

  Widget _buildContentCell(ScheduleEntry entry) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: entry.color?.withValues(alpha: 0.2) ??
                  primaryColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              entry.subject,
              style: TextStyle(
                fontSize: isCompact ? 10 : 12,
                fontWeight: FontWeight.w600,
                color: entry.color ?? primaryColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (entry.lessonTopic.isNotEmpty && !isCompact) ...[
          const SizedBox(height: 2),
          Flexible(
            child: Text(
              entry.lessonTopic,
              style: TextStyle(
                fontSize: 9,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        if (isEditable) ...[
          const SizedBox(height: 1),
          Icon(
            Icons.edit,
            size: 8,
            color: Colors.grey[500],
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyCell() {
    if (!showEmptySlots) return const SizedBox.shrink();

    return Center(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: Colors.grey[300]!,
            style: BorderStyle.solid,
            width: 1,
          ),
        ),
        child: isCompact
            ? Icon(
                isEditable
                    ? Icons.add_circle_outline
                    : Icons.remove_circle_outline,
                size: 12,
                color: Colors.grey[400],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isEditable
                        ? Icons.add_circle_outline
                        : Icons.remove_circle_outline,
                    size: 14,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    isEditable ? 'إضافة' : 'فارغة',
                    style: TextStyle(
                      fontSize: 7,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }
}

/// نموذج بيانات لخانة في الجدول
class ScheduleEntry {
  final String subject;
  final String lessonTopic;
  final String? teacherName;
  final Color? color;

  const ScheduleEntry({
    required this.subject,
    this.lessonTopic = '',
    this.teacherName,
    this.color,
  });

  bool get isEmpty => subject.isEmpty;

  factory ScheduleEntry.fromSchedulePeriod(SchedulePeriod period) {
    return ScheduleEntry(
      subject: period.subject,
      lessonTopic: '',
    );
  }

  factory ScheduleEntry.fromWeeklyPlanEntry(dynamic entry) {
    return ScheduleEntry(
      subject: entry.subject ?? '',
      lessonTopic: entry.lessonTopic ?? '',
    );
  }
}
