import 'package:flutter/material.dart';
import 'package:mobile/screens/product_list_screen.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/widgets/glass_card.dart';

class PriceBandScreen extends StatefulWidget {
  final String category;
  final String? brand;
  final List<String> keywords;

  const PriceBandScreen({
    super.key,
    required this.category,
    this.brand,
    required this.keywords,
  });

  @override
  State<PriceBandScreen> createState() => _PriceBandScreenState();
}

class _PriceBandScreenState extends State<PriceBandScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<dynamic> _priceBands = [];
  String? _errorMessage;
  final Set<int> _expandedWarnings = {};

  @override
  void initState() {
    super.initState();
    _loadPriceBands();
  }

  Future<void> _loadPriceBands() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final priceBands = await _apiService.getPriceBands(keywords: widget.keywords);
      if (!mounted) return;
      setState(() {
        _priceBands = priceBands;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onPriceBandTap(Map<String, dynamic> band) {
    final minPrice = (band['min_price'] as num?)?.toDouble() ?? 0;
    final maxPrice = band['max_price'] != null ? (band['max_price'] as num).toDouble() : null;
    final displayRange = band['display_range']?.toString() ?? '';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductListScreen(
          category: widget.category,
          brand: widget.brand,
          keywords: widget.keywords,
          sortBy: 'price_asc',
          minPrice: minPrice > 0 ? minPrice : null,
          maxPrice: maxPrice,
          priceBandLabel: displayRange,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFEAF1FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('选择预算区间'),
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
                  ? _buildErrorState()
                  : _priceBands.isEmpty
                      ? _buildEmptyState()
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GlassCard(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Icon(Icons.lightbulb_outline, color: Colors.blueGrey.shade800, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        '根据当前商品池为你推荐预算区间，点击查看对应商品',
                                        style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade800),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              ..._priceBands.asMap().entries.map((entry) {
                                return _buildPriceBandCard(
                                  entry.value as Map<String, dynamic>,
                                  entry.key,
                                );
                              }),
                            ],
                          ),
                        ),
        ),
      ),
    );
  }

  Widget _buildPriceBandCard(Map<String, dynamic> band, int index) {
    final displayRange = band['display_range']?.toString() ?? '';
    final label = band['label']?.toString() ?? '';
    final description = band['description']?.toString() ?? '';
    final count = (band['count'] as num?)?.toInt() ?? 0;
    final avgRating = band['avg_rating'] != null ? (band['avg_rating'] as num).toDouble() : null;
    final isWarning = band['is_warning'] == true;
    final accent = Theme.of(context).colorScheme.primary;
    final isExpanded = _expandedWarnings.contains(index);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        onTap: () => _onPriceBandTap(band),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            displayRange,
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: accent),
                          ),
                          const SizedBox(width: 8),
                          GlassChip(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            label: Text(
                              label,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: accent),
                            ),
                          ),
                          if (isWarning) ...[
                            const SizedBox(width: 6),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  if (isExpanded) {
                                    _expandedWarnings.remove(index);
                                  } else {
                                    _expandedWarnings.add(index);
                                  }
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.warning_amber_rounded,
                                  size: 17,
                                  color: isExpanded
                                      ? Colors.orange.shade700
                                      : Colors.orange.shade400,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (avgRating != null) ...[
                            Icon(Icons.star, size: 14, color: Colors.amber.shade700),
                            const SizedBox(width: 4),
                            Text(avgRating.toStringAsFixed(1), style: const TextStyle(fontSize: 13)),
                            const SizedBox(width: 12),
                          ],
                          Icon(Icons.inventory_2_outlined, size: 14, color: Colors.blueGrey.shade600),
                          const SizedBox(width: 4),
                          Text('$count 个商品', style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade700)),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 16, color: accent.withValues(alpha: 0.45)),
              ],
            ),
            const SizedBox(height: 10),
            Text(description, style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade700, height: 1.4)),
            if (isWarning && isExpanded) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.20)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 14, color: Colors.orange.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '购买前建议确认商品规格和适用条件',
                        style: TextStyle(fontSize: 12, color: Colors.orange.shade800, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text('加载失败', style: TextStyle(color: Colors.grey[700])),
            const SizedBox(height: 12),
            SizedBox(
              width: 120,
              child: GlassButton(label: '重试', onPressed: _loadPriceBands, filled: false, height: 44),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('暂无价格区间数据', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }
}
