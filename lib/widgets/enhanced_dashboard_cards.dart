import 'package:flutter/material.dart';
import '../utils/unified_design_system.dart';

/// Enhanced Dashboard Card with modern design and analytics
class EnhancedDashboardCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final String? subtitle;
  final String? trend;
  final bool isPositiveTrend;
  final List<double>? chartData;
  final bool showChart;
  final Widget? customContent;

  const EnhancedDashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
    this.subtitle,
    this.trend,
    this.isPositiveTrend = true,
    this.chartData,
    this.showChart = false,
    this.customContent,
  });

  @override
  State<EnhancedDashboardCard> createState() => _EnhancedDashboardCardState();
}

class _EnhancedDashboardCardState extends State<EnhancedDashboardCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Card(
              elevation: 6,
              shadowColor: widget.color.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        widget.color.withOpacity(0.1),
                        widget.color.withOpacity(0.05),
                        Colors.white,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: widget.color.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: widget.color.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              widget.icon,
                              color: widget.color,
                              size: 28,
                            ),
                          ),
                          if (widget.trend != null) _buildTrendIndicator(),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Value and Title
                      Text(
                        widget.value,
                        style: UnifiedDesignSystem.headingLarge.copyWith(
                          color: widget.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        widget.title,
                        style: UnifiedDesignSystem.bodyLarge.copyWith(
                          color: UnifiedDesignSystem.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle!,
                          style: UnifiedDesignSystem.bodySmall.copyWith(
                            color: UnifiedDesignSystem.textSecondary,
                          ),
                        ),
                      ],

                      // Chart or Custom Content
                      if (widget.showChart && widget.chartData != null) ...[
                        const SizedBox(height: 16),
                        _buildMiniChart(),
                      ] else if (widget.customContent != null) ...[
                        const SizedBox(height: 16),
                        widget.customContent!,
                      ],

                      // Action Indicator
                      if (widget.onTap != null) ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'عرض التفاصيل',
                              style: UnifiedDesignSystem.bodySmall.copyWith(
                                color: widget.color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: widget.color,
                              size: 12,
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildTrendIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: widget.isPositiveTrend
            ? UnifiedDesignSystem.successColor.withOpacity(0.1)
            : UnifiedDesignSystem.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.isPositiveTrend
              ? UnifiedDesignSystem.successColor.withOpacity(0.3)
              : UnifiedDesignSystem.errorColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.isPositiveTrend ? Icons.trending_up : Icons.trending_down,
            color: widget.isPositiveTrend
                ? UnifiedDesignSystem.successColor
                : UnifiedDesignSystem.errorColor,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            widget.trend!,
            style: UnifiedDesignSystem.bodySmall.copyWith(
              color: widget.isPositiveTrend
                  ? UnifiedDesignSystem.successColor
                  : UnifiedDesignSystem.errorColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniChart() {
    if (widget.chartData == null || widget.chartData!.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 60,
      child: CustomPaint(
        painter: MiniChartPainter(
          data: widget.chartData!,
          color: widget.color,
        ),
        size: const Size(double.infinity, 60),
      ),
    );
  }
}

/// Analytics Card for displaying detailed statistics
class AnalyticsCard extends StatelessWidget {
  final String title;
  final List<AnalyticsItem> items;
  final Color primaryColor;
  final Widget? headerAction;

  const AnalyticsCard({
    super.key,
    required this.title,
    required this.items,
    this.primaryColor = const Color(0xFF2196F3),
    this.headerAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: UnifiedDesignSystem.headingMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (headerAction != null) headerAction!,
              ],
            ),

            const SizedBox(height: 20),

            // Analytics Items
            ...items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  _buildAnalyticsItem(item),
                  if (index < items.length - 1) const SizedBox(height: 16),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsItem(AnalyticsItem item) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: item.color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.label,
                style: UnifiedDesignSystem.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (item.subtitle != null)
                Text(
                  item.subtitle!,
                  style: UnifiedDesignSystem.bodySmall.copyWith(
                    color: UnifiedDesignSystem.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              item.value,
              style: UnifiedDesignSystem.headingSmall.copyWith(
                fontWeight: FontWeight.bold,
                color: item.color,
              ),
            ),
            if (item.percentage != null)
              Text(
                '${item.percentage!.toStringAsFixed(1)}%',
                style: UnifiedDesignSystem.bodySmall.copyWith(
                  color: UnifiedDesignSystem.textSecondary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Progress Ring Card for circular progress indicators
class ProgressRingCard extends StatefulWidget {
  final String title;
  final String centerValue;
  final String centerLabel;
  final double progress;
  final Color color;
  final List<ProgressSegment> segments;

  const ProgressRingCard({
    super.key,
    required this.title,
    required this.centerValue,
    required this.centerLabel,
    required this.progress,
    required this.color,
    required this.segments,
  });

  @override
  State<ProgressRingCard> createState() => _ProgressRingCardState();
}

class _ProgressRingCardState extends State<ProgressRingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              widget.title,
              style: UnifiedDesignSystem.headingMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: ProgressRingPainter(
                          progress: _animation.value,
                          color: widget.color,
                          segments: widget.segments,
                        ),
                        size: const Size(160, 160),
                      );
                    },
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.centerValue,
                        style: UnifiedDesignSystem.headingLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: widget.color,
                        ),
                      ),
                      Text(
                        widget.centerLabel,
                        style: UnifiedDesignSystem.bodyMedium.copyWith(
                          color: UnifiedDesignSystem.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildSegmentLegend(),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentLegend() {
    return Column(
      children: widget.segments.map((segment) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: segment.color,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  segment.label,
                  style: UnifiedDesignSystem.bodyMedium,
                ),
              ),
              Text(
                segment.value,
                style: UnifiedDesignSystem.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Data models for analytics
class AnalyticsItem {
  final String label;
  final String value;
  final Color color;
  final String? subtitle;
  final double? percentage;

  AnalyticsItem({
    required this.label,
    required this.value,
    required this.color,
    this.subtitle,
    this.percentage,
  });
}

class ProgressSegment {
  final String label;
  final String value;
  final double percentage;
  final Color color;

  ProgressSegment({
    required this.label,
    required this.value,
    required this.percentage,
    required this.color,
  });
}

/// Custom painters for charts
class MiniChartPainter extends CustomPainter {
  final List<double> data;
  final Color color;

  MiniChartPainter({
    required this.data,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withOpacity(0.3),
          color.withOpacity(0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    final fillPath = Path();

    final stepX = size.width / (data.length - 1);
    final maxY = data.reduce((a, b) => a > b ? a : b);
    final minY = data.reduce((a, b) => a < b ? a : b);
    final range = maxY - minY;

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = size.height - ((data[i] - minY) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw dots
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = size.height - ((data[i] - minY) / range) * size.height;
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final List<ProgressSegment> segments;

  ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.segments,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Draw background circle
    final backgroundPaint = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Draw progress segments
    double startAngle = -90 * (3.14159 / 180); // Start from top

    for (final segment in segments) {
      final sweepAngle = (segment.percentage / 100) * 2 * 3.14159 * progress;

      final segmentPaint = Paint()
        ..color = segment.color
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        segmentPaint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
