import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mobile/widgets/glass_card.dart';

class PriceHistoryScreen extends StatefulWidget {
  final String productName;
  final double currentPrice;

  const PriceHistoryScreen({
    super.key,
    required this.productName,
    required this.currentPrice,
  });

  @override
  State<PriceHistoryScreen> createState() => _PriceHistoryScreenState();
}

class _PriceHistoryScreenState extends State<PriceHistoryScreen> {
  late final List<double> _prices;
  late final double _minPrice;
  late final double _maxPrice;
  late final double _avgPrice;
  late final int _minIndex;
  late final int _maxIndex;

  static const _days = 180;

  @override
  void initState() {
    super.initState();
    _prices = _generatePrices();
    _minPrice = _prices.reduce(min);
    _maxPrice = _prices.reduce(max);
    _avgPrice = _prices.reduce((a, b) => a + b) / _prices.length;
    _minIndex = _prices.indexOf(_minPrice);
    _maxIndex = _prices.indexOf(_maxPrice);
  }

  List<double> _generatePrices() {
    final rng = Random(widget.productName.hashCode);
    final base = widget.currentPrice;
    final prices = <double>[];

    // Walk backwards from current price over 180 days using mean-reverting random walk
    double price = base;
    for (int i = _days - 1; i >= 0; i--) {
      prices.insert(0, double.parse(price.toStringAsFixed(2)));
      final drift = (base - price) * 0.03;
      final shock = (rng.nextDouble() - 0.48) * base * 0.04;
      price = (price + drift + shock).clamp(base * 0.70, base * 1.35);
    }

    // Ensure the last element is the current price
    prices[_days - 1] = base;

    // Force at least one clearly visible high and low within ±20%
    final highIdx = 20 + rng.nextInt(80);
    final lowIdx = 110 + rng.nextInt(50);
    prices[highIdx] = double.parse((base * (1.15 + rng.nextDouble() * 0.05)).toStringAsFixed(2));
    prices[lowIdx] = double.parse((base * (0.78 + rng.nextDouble() * 0.05)).toStringAsFixed(2));

    return prices;
  }

  String get _aiConclusion {
    final position = (widget.currentPrice - _minPrice) / (_maxPrice - _minPrice);
    if (position <= 0.30) {
      return '当前价格处于近期低位，是较好的购入时机。';
    } else if (position >= 0.70) {
      return '当前价格高于近期均价，建议等待降价后再购入。';
    } else {
      final diff = ((widget.currentPrice - _avgPrice) / _avgPrice * 100).abs();
      if (widget.currentPrice <= _avgPrice) {
        return '当前价格略低于近期均价 ${diff.toStringAsFixed(0)}%，性价比尚可。';
      } else {
        return '当前价格略高于近期均价 ${diff.toStringAsFixed(0)}%，可稍作等待。';
      }
    }
  }

  IconData get _conclusionIcon {
    final position = (widget.currentPrice - _minPrice) / (_maxPrice - _minPrice);
    if (position <= 0.30) return Icons.thumb_up_rounded;
    if (position >= 0.70) return Icons.hourglass_top_rounded;
    return Icons.info_outline_rounded;
  }

  Color _conclusionColor(ColorScheme cs) {
    final position = (widget.currentPrice - _minPrice) / (_maxPrice - _minPrice);
    if (position <= 0.30) return Colors.green.shade600;
    if (position >= 0.70) return Colors.orange.shade700;
    return cs.primary;
  }

  List<FlSpot> get _spots => List.generate(
        _days,
        (i) => FlSpot(i.toDouble(), _prices[i]),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFEAF1FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text(
              widget.productName,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '近180天价格走势',
              style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade600),
            ),
          ],
        ),
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatRow(cs),
                const SizedBox(height: 16),
                _buildChart(cs),
                const SizedBox(height: 16),
                _buildLegend(cs),
                const SizedBox(height: 16),
                _buildConclusion(cs),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(ColorScheme cs) {
    return Row(
      children: [
        _buildStatCard('历史最低', '¥${_minPrice.toStringAsFixed(0)}', Colors.green.shade600, Icons.arrow_downward_rounded),
        const SizedBox(width: 10),
        _buildStatCard('当前价格', '¥${widget.currentPrice.toStringAsFixed(0)}', cs.primary, Icons.radio_button_checked),
        const SizedBox(width: 10),
        _buildStatCard('历史最高', '¥${_maxPrice.toStringAsFixed(0)}', Colors.red.shade600, Icons.arrow_upward_rounded),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(ColorScheme cs) {
    final chartMin = (_minPrice * 0.92).floorToDouble();
    final chartMax = (_maxPrice * 1.06).ceilToDouble();

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
      child: SizedBox(
        height: 220,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: (_days - 1).toDouble(),
            minY: chartMin,
            maxY: chartMax,
            clipData: const FlClipData.all(),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: (chartMax - chartMin) / 4,
              getDrawingHorizontalLine: (_) => FlLine(
                color: Colors.blueGrey.withValues(alpha: 0.12),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 46,
                  interval: (chartMax - chartMin) / 4,
                  getTitlesWidget: (value, _) => Text(
                    '¥${value.toInt()}',
                    style: TextStyle(fontSize: 10, color: Colors.blueGrey.shade500),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  interval: 30,
                  getTitlesWidget: (value, _) {
                    final daysAgo = _days - 1 - value.toInt();
                    if (daysAgo == 0) return _axisText('今天');
                    if (daysAgo % 30 == 0) return _axisText('$daysAgo天前');
                    return const SizedBox.shrink();
                  },
                ),
              ),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: _spots,
                isCurved: true,
                curveSmoothness: 0.3,
                color: cs.primary,
                barWidth: 2,
                dotData: FlDotData(
                  show: true,
                  checkToShowDot: (spot, _) =>
                      spot.x == _maxIndex.toDouble() ||
                      spot.x == _minIndex.toDouble() ||
                      spot.x == (_days - 1).toDouble(),
                  getDotPainter: (spot, percent, barData, index) {
                    final Color dotColor;
                    if (spot.x == _maxIndex.toDouble()) {
                      dotColor = Colors.red.shade600;
                    } else if (spot.x == _minIndex.toDouble()) {
                      dotColor = Colors.green.shade600;
                    } else {
                      dotColor = cs.primary;
                    }
                    return FlDotCirclePainter(
                      radius: 5,
                      color: dotColor,
                      strokeWidth: 2,
                      strokeColor: Colors.white,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      cs.primary.withValues(alpha: 0.18),
                      cs.primary.withValues(alpha: 0.01),
                    ],
                  ),
                ),
              ),
            ],
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                HorizontalLine(
                  y: widget.currentPrice,
                  color: cs.primary.withValues(alpha: 0.4),
                  strokeWidth: 1,
                  dashArray: [6, 4],
                ),
                HorizontalLine(
                  y: _avgPrice,
                  color: Colors.orange.withValues(alpha: 0.35),
                  strokeWidth: 1,
                  dashArray: [4, 4],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _axisText(String text) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(text, style: TextStyle(fontSize: 9, color: Colors.blueGrey.shade400)),
      );

  Widget _buildLegend(ColorScheme cs) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _legendItem(Colors.red.shade600, '历史最高价'),
        _legendItem(Colors.green.shade600, '历史最低价'),
        _legendItem(cs.primary, '当前价格'),
        _legendItem(Colors.orange.shade400, '近期均价', dashed: true),
      ],
    );
  }

  Widget _legendItem(Color color, String label, {bool dashed = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dashed
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  3,
                  (i) => Container(
                    width: 4,
                    height: 2,
                    margin: const EdgeInsets.only(right: 2),
                    color: color,
                  ),
                ),
              )
            : Container(width: 14, height: 2, color: color),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade700)),
      ],
    );
  }

  Widget _buildConclusion(ColorScheme cs) {
    final color = _conclusionColor(cs);
    return GlassCard(
      padding: const EdgeInsets.all(16),
      backgroundColor: color.withValues(alpha: 0.06),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_conclusionIcon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _aiConclusion,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
