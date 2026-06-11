import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mobile/screens/price_compare_screen.dart';
import 'package:mobile/screens/product_detail_screen.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/utils/image_helper.dart';
import 'package:mobile/widgets/glass_card.dart';
import 'package:mobile/widgets/shimmer_placeholder.dart';

class ProductListScreen extends StatefulWidget {
  final String category;
  final String? brand;
  final String? color;
  final String? sortBy;
  final String? shopType;
  final List<String>? keywords;
  final String? action;
  final String? preferenceChange;
  final double? minPrice;
  final double? maxPrice;
  final String? priceBandLabel;

  const ProductListScreen({
    super.key,
    required this.category,
    this.brand,
    this.color,
    this.sortBy,
    this.shopType,
    this.keywords,
    this.action,
    this.preferenceChange,
    this.minPrice,
    this.maxPrice,
    this.priceBandLabel,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _filterController = TextEditingController();
  late final PageController _pageController;

  static const _sortOptions = [
    ('recommended', '综合推荐'),
    ('price_asc', '价格'),
    ('sales', '销量'),
    ('rating', '评分'),
  ];

  // Per-tab state maps
  final Map<int, List<dynamic>> _tabProducts = {};
  final Map<int, bool> _tabIsLoading = {};
  final Map<int, String?> _tabErrorMessage = {};

  int _currentTabIndex = 0;
  bool _isFiltering = false;

  double? _minPrice;
  double? _maxPrice;
  double? _minRating;
  String? _nlShopType;
  String? _nlColor;
  String? _nlBrand;

  bool get _hasActiveFilters =>
      _minPrice != null ||
      _maxPrice != null ||
      _minRating != null ||
      _nlShopType != null ||
      _nlColor != null ||
      _nlBrand != null;

  String get _strategyLabel {
    switch (widget.action) {
      case 'filter_official':
        return '当前策略：只看官方渠道';
      case 'similar_style':
        return '当前策略：相似商品推荐';
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();
    final initialIndex = _sortOptions.indexWhere((o) => o.$1 == (widget.sortBy ?? 'recommended'));
    _currentTabIndex = initialIndex >= 0 ? initialIndex : 0;
    _pageController = PageController(initialPage: _currentTabIndex);
    _nlShopType = widget.shopType;
    _maxPrice = widget.maxPrice;
    _searchProductsForTab(_currentTabIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _filterController.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    setState(() => _currentTabIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
    if (_tabProducts[index] == null && _tabIsLoading[index] != true) {
      _searchProductsForTab(index);
    }
  }

  Future<void> _searchProductsForTab(int tabIndex, {bool forceReload = false}) async {
    if (!forceReload && _tabIsLoading[tabIndex] == true) return;

    setState(() {
      _tabIsLoading[tabIndex] = true;
      _tabErrorMessage[tabIndex] = null;
    });

    final sortBy = _sortOptions[tabIndex].$1;

    try {
      final searchKeywords = widget.keywords ?? [
        widget.category,
        if (widget.color != null && widget.color!.isNotEmpty) widget.color!,
        if (widget.brand != null && widget.brand!.isNotEmpty) widget.brand!,
      ];

      String? brandToUse = _nlBrand;
      if (brandToUse == null) {
        if (widget.action == 'sort_by_price') {
          brandToUse = widget.brand;
        } else if (widget.action == 'compare_models' || widget.action == 'similar_style') {
          brandToUse = null;
        } else {
          brandToUse = widget.brand;
        }
      }

      final result = await _apiService.searchProducts(
        keywords: searchKeywords,
        sortBy: sortBy,
        brand: (brandToUse != null && brandToUse.isNotEmpty) ? brandToUse : null,
        shopType: _nlShopType,
        minPrice: _minPrice ?? widget.minPrice,
        maxPrice: _maxPrice ?? widget.maxPrice,
        minRating: _minRating,
        color: _nlColor,
      );

      if (mounted) {
        setState(() {
          _tabProducts[tabIndex] = result['items'] ?? [];
          _tabIsLoading[tabIndex] = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _tabErrorMessage[tabIndex] = e.toString();
          _tabIsLoading[tabIndex] = false;
        });
      }
    }
  }

  Future<void> _reloadAllLoadedTabs() async {
    for (int i = 0; i < _sortOptions.length; i++) {
      if (_tabProducts[i] != null || _tabIsLoading[i] == true) {
        await _searchProductsForTab(i, forceReload: true);
      }
    }
  }

  Future<void> _applyNaturalLanguageFilter() async {
    final query = _filterController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isFiltering = true);

    try {
      final result = await _apiService.applyNaturalLanguageFilter(query);

      if (mounted) {
        setState(() {
          if (result['min_price'] != null) {
            _minPrice = (result['min_price'] as num).toDouble();
          }
          if (result['max_price'] != null) {
            _maxPrice = (result['max_price'] as num).toDouble();
          }
          if (result['min_rating'] != null) {
            _minRating = (result['min_rating'] as num).toDouble();
          }
          if (result['shop_type'] != null) {
            _nlShopType = result['shop_type'] as String;
          }
          if (result['color'] != null) {
            _nlColor = result['color'] as String;
          }
          if (result['brand'] != null) {
            _nlBrand = result['brand'] as String;
          }
          _isFiltering = false;
        });

        _filterController.clear();
        await _reloadAllLoadedTabs();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isFiltering = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('筛选解析失败: $e')),
        );
      }
    }
  }

  void _clearFilter(String filterKey) {
    setState(() {
      switch (filterKey) {
        case 'min_price':
          _minPrice = null;
          break;
        case 'max_price':
          _maxPrice = null;
          break;
        case 'price_range':
          _minPrice = null;
          _maxPrice = null;
          break;
        case 'min_rating':
          _minRating = null;
          break;
        case 'shop_type':
          _nlShopType = null;
          break;
        case 'color':
          _nlColor = null;
          break;
        case 'brand':
          _nlBrand = null;
          break;
      }
    });
    _reloadAllLoadedTabs();
  }

  void _clearAllFilters() {
    setState(() {
      _minPrice = null;
      _maxPrice = null;
      _minRating = null;
      _nlShopType = null;
      _nlColor = null;
      _nlBrand = null;
    });
    _reloadAllLoadedTabs();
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
        title: Column(
          children: [
            Text(widget.category),
            if (_strategyLabel.isNotEmpty)
              Text(
                _strategyLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: Colors.blueGrey.shade400,
                ),
              ),
          ],
        ),
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              if (widget.preferenceChange != null) _buildPreferenceBanner(),
              if (widget.priceBandLabel != null) _buildPriceBandBanner(),
              _buildSortPills(),
              _buildNlFilterBar(),
              if (_hasActiveFilters) _buildActiveFiltersChips(),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _sortOptions.length,
                  onPageChanged: (index) {
                    setState(() => _currentTabIndex = index);
                    if (_tabProducts[index] == null && _tabIsLoading[index] != true) {
                      _searchProductsForTab(index);
                    }
                  },
                  itemBuilder: (context, index) => _buildTabPage(index),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildSortPills() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(6),
        backgroundColor: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(24),
        child: Row(
          children: _sortOptions.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            final selected = _currentTabIndex == index;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < _sortOptions.length - 1 ? 6 : 0),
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
                      onTap: () => _switchTab(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: Text(
                          option.$2,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.blueGrey.shade900 : Colors.blueGrey.shade600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabPage(int tabIndex) {
    final isLoading = _tabIsLoading[tabIndex] == true;
    final errorMessage = _tabErrorMessage[tabIndex];
    final products = _tabProducts[tabIndex] ?? [];

    if (isLoading && products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null && products.isEmpty) {
      return _buildErrorState(() => _searchProductsForTab(tabIndex, forceReload: true));
    }

    if (products.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index] as Map<String, dynamic>;
        return _buildProductCard(product);
      },
    );
  }

  Widget _buildPreferenceBanner() {
    final colorScheme = Theme.of(context).colorScheme;
    return GlassSurface(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderRadius: BorderRadius.circular(16),
      backgroundColor: colorScheme.secondary.withValues(alpha: 0.08),
      child: Row(
        children: [
          Icon(Icons.tune, size: 15, color: colorScheme.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text('当前偏好：${widget.preferenceChange}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: colorScheme.onSurface)),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBandBanner() {
    final colorScheme = Theme.of(context).colorScheme;
    return GlassSurface(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderRadius: BorderRadius.circular(16),
      backgroundColor: colorScheme.tertiary.withValues(alpha: 0.08),
      child: Row(
        children: [
          Icon(Icons.price_check, size: 15, color: colorScheme.tertiary),
          const SizedBox(width: 8),
          Expanded(
            child: Text('当前价格区间：${widget.priceBandLabel} · 按价格升序排列', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: colorScheme.onSurface)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState([VoidCallback? onRetry]) {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text('加载失败', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 16),
            GlassButton(
              label: '重试',
              onPressed: onRetry ?? () => _searchProductsForTab(_currentTabIndex, forceReload: true),
              filled: false,
              height: 44,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('暂无相关商品', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text('试试更换关键词或筛选条件', style: TextStyle(fontSize: 13, color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }

  Widget _buildNlFilterBar() {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.08),
                    blurRadius: 16,
                    spreadRadius: 2,
                    offset: const Offset(0, 2),
                  ),
                  const BoxShadow(
                    color: Color(0x08000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _filterController,
                enabled: !_isFiltering,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                decoration: InputDecoration(
                  hintText: '输入任何约束条件，例如：500元以内旗舰店',
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: Colors.blueGrey.shade500,
                  ),
                  prefixIcon: Icon(
                    Icons.auto_awesome_outlined,
                    size: 18,
                    color: primary.withValues(alpha: 0.6),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: primary.withValues(alpha: 0.14),
                      width: 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: primary.withValues(alpha: 0.14),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: primary.withValues(alpha: 0.45),
                      width: 1.4,
                    ),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                onSubmitted: (_) => _applyNaturalLanguageFilter(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Solid-fill filter button — clearly actionable.
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _isFiltering ? null : _applyNaturalLanguageFilter,
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(64, 50),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isFiltering
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      '筛选',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFiltersChips() {
    final chips = <Widget>[];

    if (_minPrice != null && _maxPrice != null) {
      chips.add(_buildFilterChip('${_minPrice!.toInt()}~${_maxPrice!.toInt()}元', 'price_range'));
    } else if (_minPrice != null) {
      chips.add(_buildFilterChip('价格≥${_minPrice!.toInt()}元', 'min_price'));
    } else if (_maxPrice != null) {
      chips.add(_buildFilterChip('价格≤${_maxPrice!.toInt()}元', 'max_price'));
    }
    if (_minRating != null) {
      chips.add(_buildFilterChip('评分≥$_minRating', 'min_rating'));
    }
    if (_nlShopType != null) {
      chips.add(_buildFilterChip(_nlShopType!, 'shop_type'));
    }
    if (_nlColor != null) {
      chips.add(_buildFilterChip(_nlColor!, 'color'));
    }
    if (_nlBrand != null) {
      chips.add(_buildFilterChip(_nlBrand!, 'brand'));
    }

    if (chips.length > 1) {
      chips.add(
        GlassChip(
          onTap: _clearAllFilters,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          label: Text('清除全部', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade700)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: chips.map((chip) => Padding(padding: const EdgeInsets.only(right: 8), child: chip)).toList(),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String filterKey) {
    final color = Theme.of(context).colorScheme.primary;
    return GlassChip(
      onTap: () => _clearFilter(filterKey),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      backgroundColor: color.withValues(alpha: 0.08),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: color)),
          const SizedBox(width: 4),
          Icon(Icons.close, size: 14, color: color),
        ],
      ),
    );
  }

  static const Map<String, Color> _platformColors = {
    '京东': Color(0xFFE1251B),
    '天猫': Color(0xFFFF4400),
    '拼多多': Color(0xFFE02E24),
    '唯品会': Color(0xFFD71A5B),
  };

  Widget _buildProductCard(Map<String, dynamic> product) {
    final platform = product['platform']?.toString() ?? '';
    final platformColor = _platformColors[platform] ?? Colors.blueGrey;
    final hasModel = product['model'] != null && product['model'].toString().isNotEmpty;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(product, size: 100),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product['name']?.toString() ?? '',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasModel) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PriceCompareScreen(
                                category: widget.category,
                                brand: product['brand']?.toString(),
                                model: product['model']?.toString(),
                              ),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF00E5FF), Color(0xFF6D5BFF)],
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              '多平台比价',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('¥${product['price']}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red[700])),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      GlassChip(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        backgroundColor: platformColor.withValues(alpha: 0.10),
                        label: Text(platform, style: TextStyle(fontSize: 10, color: platformColor, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(product['shop_type']?.toString() ?? '', style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade500), overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      Text(' ${ImageHelper.formatRating(product['rating'])} ', style: const TextStyle(fontSize: 12)),
                      Text('销量 ${ImageHelper.formatSales(product['sales'])}', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade500)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(Map<String, dynamic> product, {double size = 100}) {
    final imageUrl = ImageHelper.getProductImageUrl(product);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => ShimmerPlaceholder(width: size, height: size),
        errorWidget: (context, url, error) => Container(
          width: size,
          height: size,
          color: Colors.grey[200],
          child: Icon(Icons.image_not_supported_outlined, size: size * 0.4, color: Colors.grey[400]),
        ),
      ),
    );
  }
}
