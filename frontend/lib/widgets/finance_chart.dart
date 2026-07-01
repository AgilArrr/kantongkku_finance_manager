import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FinanceChartPoint {
  final String label;
  final double value;
  final Color color;

  const FinanceChartPoint({
    required this.label,
    required this.value,
    required this.color,
  });
}

enum FinanceChartType { bars, line }

class FinanceChart extends StatefulWidget {
  final String title;
  final List<FinanceChartPoint> points;
  final FinanceChartType type;
  final double? maxValue;
  final List<Widget>? badges;
  final bool showPeriodToggle;
  final List<String>? periodLabels;
  final ValueChanged<int>? onPeriodChanged;
  final int? initialSelectedPeriod;

  const FinanceChart({
    super.key,
    required this.title,
    required this.points,
    this.type = FinanceChartType.bars,
    this.maxValue,
    this.badges,
    this.showPeriodToggle = false,
    this.periodLabels,
    this.onPeriodChanged,
    this.initialSelectedPeriod,
  });

  @override
  State<FinanceChart> createState() => _FinanceChartState();
}

class _FinanceChartState extends State<FinanceChart> {
  int _selectedPeriod = 0;
  FinanceChartPoint? _activePoint;

  @override
  void initState() {
    super.initState();
    _selectedPeriod = widget.initialSelectedPeriod ?? 0;
  }

  @override
  void didUpdateWidget(covariant FinanceChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSelectedPeriod != widget.initialSelectedPeriod) {
      _selectedPeriod = widget.initialSelectedPeriod ?? 0;
    }
  }

  FinanceChartPoint? _findNearestPoint(Offset localPosition, Size size) {
    if (widget.points.isEmpty) {
      return null;
    }

    final contentTop = 12.0;
    final contentBottom = size.height - 28.0;
    final contentLeft = 20.0;
    final contentRight = size.width - 10.0;
    final maxValue = widget.maxValue ?? widget.points.map((point) => point.value.abs()).reduce(math.max);
    final count = widget.points.length;

    FinanceChartPoint? nearest;
    double nearestDistance = double.infinity;

    for (var index = 0; index < count; index++) {
      final point = widget.points[index];
      final x = count == 1
          ? (contentLeft + contentRight) / 2
          : contentLeft + ((contentRight - contentLeft) / (count - 1)) * index;
      final normalized = maxValue <= 0 ? 0.0 : (point.value / maxValue).clamp(-1.0, 1.0);
      final y = contentBottom - ((contentBottom - contentTop) * normalized);
      final dx = localPosition.dx - x;
      final dy = localPosition.dy - y;
      final distance = dx * dx + dy * dy;
      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearest = point;
      }
    }

    return nearestDistance < 1600 ? nearest : null;
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    if (points.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text('Belum ada data cukup untuk chart.'),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
              ),
              if (widget.showPeriodToggle && widget.periodLabels != null) ...[
                ...List.generate(widget.periodLabels!.length, (index) {
                  final isSelected = _selectedPeriod == index;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedPeriod = index);
                        widget.onPeriodChanged?.call(index);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryDark : AppColors.iconBcaBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          widget.periodLabels![index],
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppColors.textPrimary),
                        ),
                      ),
                    ),
                  );
                })
              ],
            ],
          ),
          if (widget.badges != null && widget.badges!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: widget.badges!),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      onHover: (event) {
                        final nearest = _findNearestPoint(event.localPosition, constraints.biggest);
                        if (nearest != null) {
                          setState(() => _activePoint = nearest);
                        }
                      },
                      child: GestureDetector(
                        onTapDown: (details) {
                          final nearest = _findNearestPoint(details.localPosition, constraints.biggest);
                          setState(() => _activePoint = nearest);
                        },
                        child: CustomPaint(
                          painter: _FinanceChartPainter(
                            points: points,
                            chartType: widget.type,
                            maxValue: widget.maxValue ?? points.map((point) => point.value.abs()).reduce(math.max),
                          ),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                    if (_activePoint != null)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryDark,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${_activePoint!.label}: ${_activePoint!.value.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FinanceChartPainter extends CustomPainter {
  final List<FinanceChartPoint> points;
  final FinanceChartType chartType;
  final double maxValue;

  _FinanceChartPainter({required this.points, required this.chartType, required this.maxValue});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.textSecondary.withOpacity(0.12)
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = AppColors.textSecondary.withOpacity(0.3)
      ..strokeWidth = 1.2;

    final contentTop = 12.0;
    final contentBottom = size.height - 28.0;
    final contentLeft = 20.0;
    final contentRight = size.width - 10.0;

    for (var i = 0; i <= 4; i++) {
      final y = contentTop + ((contentBottom - contentTop) / 4) * i;
      canvas.drawLine(Offset(contentLeft, y), Offset(contentRight, y), gridPaint);
    }
    canvas.drawLine(Offset(contentLeft, contentBottom), Offset(contentRight, contentBottom), axisPaint);

    if (chartType == FinanceChartType.bars) {
      final itemWidth = (contentRight - contentLeft) / points.length;
      for (var index = 0; index < points.length; index++) {
        final point = points[index];
        final normalized = maxValue <= 0 ? 0.0 : (point.value.abs() / maxValue).clamp(0.0, 1.0);
        final barHeight = (contentBottom - contentTop) * normalized;
        final x = contentLeft + itemWidth * index + 8;
        final y = point.value >= 0 ? contentBottom - barHeight : contentBottom;
        final rect = Rect.fromLTWH(x, y, itemWidth - 16, barHeight.abs());
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(10)),
          Paint()..color = point.color.withOpacity(0.9),
        );

        final labelPainter = TextPainter(
          text: TextSpan(text: point.label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          textDirection: TextDirection.ltr,
        )..layout();
        labelPainter.paint(canvas, Offset(x + 2, contentBottom + 6));
      }
    } else {
      final path = Path();
      final dotPaint = Paint()..style = PaintingStyle.fill;
      final linePaint = Paint()
        ..color = AppColors.primaryDark
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;

      for (var index = 0; index < points.length; index++) {
        final point = points[index];
        final x = contentLeft + ((contentRight - contentLeft) / (points.length - 1)) * index;
        final normalized = maxValue <= 0 ? 0.0 : (point.value / maxValue).clamp(-1.0, 1.0);
        final y = contentBottom - ((contentBottom - contentTop) * normalized);

        if (index == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }

        canvas.drawCircle(Offset(x, y), 4, dotPaint..color = point.color);
      }

      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
