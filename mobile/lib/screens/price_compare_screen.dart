import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mobile/screens/product_detail_screen.dart';
import 'package:mobile/screens/product_list_screen.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/utils/image_helper.dart';
import 'package:mobile/widgets/glass_card.dart';

class PriceCompareScreen extends StatefulWidget {
  final String category;
  final String? brand;
  final String? model;
  const PriceCompareScreen({super.key, required this.category, this.brand, this.model});

  @override
  State<PriceCompareScreen> createState() => _PriceCompareScreenState();
}

class _PriceCompareScreenState extends State<PriceCompareScreen> {
  final ApiService _apiService = ApiService();
  static const _platforms = ['全部', '京东', '淘宝', '拼多多', '唯品会'];
  static const _platformColors = {
    '京东': Color(0xFFE1251B),
    '淘宝': Color(0xFFFF4400),
    '拼多多': Color(0xFFE02E24),
    '唯品会': Color(0xFFD71A5B),
  };

  late final PageController _pageController;
  bool _isLoading = true;
  List<Map<String, dynamic>> _products = [];
  String? _error;
  String _platform = '全部';

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await _apiService.compareProducts(category: widget.category, brand: widget.brand, model: widget.model);
      if (!mounted) return;
      setState(() {
        _products = ((result['items'] as List<dynamic>?) ?? [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _productsFor(String platform) => platform == '全部' ? _products : _products.where((p) => p['platform'] == platform).toList();

  Map<String, dynamic>? get _cheapest {
    if (_products.isEmpty) return null;
    Map<String, dynamic>? cheapest;
    for (final product in _products) {
      final price = product['price'];
      if (price is! num) continue;
      final currentPrice = cheapest?['price'];
      if (cheapest == null || currentPrice is! num || price < currentPrice) {
        cheapest = product;
      }
    }
    return cheapest;
  }

  Color _colorFor(String platform) => _platformColors[platform] ?? Colors.grey;

  void _switchPlatform(String platform) {
    final index = _platforms.indexOf(platform);
    if (index < 0) return;
    setState(() => _platform = platform);
    _pageController.animateToPage(index, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFEAF1FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Column(children: [
          Text(widget.model ?? widget.category, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('跨平台比价', style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade600)),
        ]),
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? _buildErrorState()
                  : _products.isEmpty
                      ? _buildEmptyState()
                      : Column(children: [
                          if (_cheapest != null) Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 10), child: _header(_cheapest!)),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _tabs()),
                          const SizedBox(height: 8),
                          Expanded(
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: _platforms.length,
                              onPageChanged: (i) => setState(() => _platform = _platforms[i]),
                              itemBuilder: (_, i) {
                                final platform = _platforms[i];
                                final items = _productsFor(platform);
                                if (items.isEmpty) return Center(child: Text('暂无$platform商品'));
                                return ListView.builder(
                                  key: PageStorageKey('price_compare_$platform'),
                                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                                  itemCount: items.length,
                                  itemBuilder: (_, index) => _card(items[index]),
                                );
                              },
                            ),
                          ),
                        ]),
        ),
      ),
    );
  }

  Widget _header(Map<String, dynamic> c) {
    final price = (c['price'] as num).toStringAsFixed(0);
    final platform = c['platform']?.toString() ?? '';
    return GlassCard(
      padding: const EdgeInsets.all(16),
      backgroundColor: Colors.white.withValues(alpha: 0.08),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: CachedNetworkImage(
            imageUrl: c['image_url']?.toString() ?? '', width: 88, height: 88, fit: BoxFit.cover,
            errorWidget: (_, _, _) => Container(width: 88, height: 88, color: Colors.white.withValues(alpha: 0.25), child: const Icon(Icons.image)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.model ?? widget.category, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('¥$price', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.red.shade700)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('$platform 最低价', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade700)),
            ),
          ]),
        ])),
      ]),
    );
  }

  Widget _tabs() {
    return GlassCard(
      padding: const EdgeInsets.all(6),
      backgroundColor: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(24),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: _platforms.map((p) {
          final selected = _platform == p;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: selected ? Colors.white.withValues(alpha: 0.10) : Colors.transparent,
                boxShadow: selected
                    ? [BoxShadow(color: Colors.white.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6))]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _switchPlatform(p),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: Text(
                      p,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? Colors.blueGrey.shade900 : Colors.blueGrey.shade600),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList()),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
              const SizedBox(height: 16),
              Text(
                '加载失败',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade800),
              ),
              const SizedBox(height: 8),
              Text(
                _error ?? '未知错误',
                style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassButton(
                    label: '返回上一页',
                    onPressed: () => Navigator.pop(context),
                    filled: false,
                    height: 44,
                  ),
                  const SizedBox(width: 12),
                  GlassButton(
                    label: '重试',
                    onPressed: _load,
                    filled: true,
                    height: 44,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Align(
      alignment: const Alignment(0, -0.25),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.blueGrey.shade400),
              const SizedBox(height: 16),
              Text(
                '未找到该型号的比价数据',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade800),
              ),
              const SizedBox(height: 8),
              Text(
                '暂无该型号的商品信息，可以返回修改识别结果或查看同类商品',
                style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 220,
                    child: GlassButton(
                      label: '返回修改识别结果',
                      onPressed: () => Navigator.pop(context),
                      filled: false,
                      height: 44,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 220,
                    child: GlassButton(
                      label: '查看同类商品',
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductListScreen(
                              category: widget.category,
                              keywords: [widget.category],
                            ),
                          ),
                        );
                      },
                      filled: true,
                      height: 44,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(Map<String, dynamic> p) {
    final platform = p['platform']?.toString() ?? '';
    final price = p['price'] as num;
    final color = _colorFor(platform);
    final isLowest = _cheapest != null && p['id'] == _cheapest!['id'];
    final rating = p['rating'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
        padding: const EdgeInsets.all(12),
        backgroundColor: isLowest ? const Color(0xFF00E5FF).withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: isLowest ? const Color(0xFF6D5BFF).withValues(alpha: 0.42) : Colors.white.withValues(alpha: 0.12), width: 1),
        child: Row(children: [
          Stack(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CachedNetworkImage(
                imageUrl: p['image_url']?.toString() ?? '', width: 84, height: 84, fit: BoxFit.cover,
                errorWidget: (_, _, _) => Container(width: 84, height: 84, color: Colors.white.withValues(alpha: 0.25), child: const Icon(Icons.image)),
              ),
            ),
            if (isLowest)
              Positioned(
                top: 0,
                left: 0,
                child: NeonGradientBadge(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), bottomRight: Radius.circular(10)),
                  child: const Text('最低价', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
          ]),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
                child: Text(platform, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(p['shop_type']?.toString() ?? '', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600), overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 8),
            Text(p['name']?.toString() ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.35)),
            const SizedBox(height: 10),
            Text('¥${price.toStringAsFixed(2)}', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Colors.red.shade700)),
            const SizedBox(height: 6),
            Row(children: [
              if (rating != null) ...[
                const Icon(Icons.star_rounded, size: 15, color: Colors.amber),
                Text(' ${ImageHelper.formatRating(rating)}', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade700)),
              ],
              if (rating != null && p['sales'] != null) const SizedBox(width: 10),
              if (p['sales'] != null) ...[
                Icon(Icons.local_fire_department_outlined, size: 14, color: Colors.blueGrey.shade400),
                Text(' ${ImageHelper.formatSales(p['sales'])}', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade700)),
              ],
            ]),
          ])),
          Icon(Icons.chevron_right_rounded, color: Colors.blueGrey.shade400, size: 20),
        ]),
      ),
    );
  }
}
