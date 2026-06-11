import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mobile/models/recognition_state.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/screens/model_search_screen.dart';
import 'package:mobile/screens/price_history_screen.dart';
import 'package:mobile/screens/product_list_screen.dart';
import 'package:mobile/screens/price_compare_screen.dart';
import 'package:mobile/widgets/ai_loading_animations.dart';
import 'package:mobile/widgets/glass_card.dart';

class ResultScreen extends StatefulWidget {
  final String imagePath;
  final bool useMockData;

  const ResultScreen({
    super.key,
    required this.imagePath,
    this.useMockData = false,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final ApiService _apiService = ApiService();

  RecognitionState _state = RecognitionLoading();
  final bool _useBentoLayout = true;

  String? _editedBrand;
  String? _editedColor;
  String? _editedStyle;

  // Inline chip editing state
  String? _editingKey;
  final TextEditingController _inlineEditController = TextEditingController();
  final FocusNode _inlineEditFocus = FocusNode();

  final bool _useFullScreenSearch = false;

  // Overlay floating panel state (mode B)
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  final TextEditingController _modelController = TextEditingController();
  final FocusNode _modelFocusNode = FocusNode();
  List<String> _modelSuggestions = [];
  bool _isLoadingModels = false;

  static const String _pillHeroTag = 'model_search_pill';

  @override
  void initState() {
    super.initState();
    _recognizeProduct();
    _modelFocusNode.addListener(_onModelFocusChanged);
  }

  @override
  void dispose() {
    _hideFloatingPanel();
    _modelController.dispose();
    _modelFocusNode.removeListener(_onModelFocusChanged);
    _modelFocusNode.dispose();
    _inlineEditController.dispose();
    _inlineEditFocus.dispose();
    super.dispose();
  }

  void _onModelFocusChanged() {
    if (_modelFocusNode.hasFocus && _overlayEntry == null) {
      _showFloatingPanel();
      _loadModelSuggestions();
    } else if (!_modelFocusNode.hasFocus && _overlayEntry != null) {
      _hideFloatingPanel();
    }
  }

  void _showFloatingPanel() {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Semi-transparent backdrop
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                _modelFocusNode.unfocus();
                _hideFloatingPanel();
              },
              child: Container(
                color: Colors.black.withValues(alpha: 0.15),
              ),
            ),
          ),
          // Floating suggestion panel
          Positioned(
            width: MediaQuery.of(context).size.width - 32,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(0, 58),
              child: Material(
                elevation: 12,
                borderRadius: BorderRadius.circular(20),
                color: Colors.white.withValues(alpha: 0.96),
                shadowColor: Colors.black.withValues(alpha: 0.25),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 320),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.blueGrey.withValues(alpha: 0.08),
                      width: 1,
                    ),
                  ),
                  child: _isLoadingModels
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : _modelSuggestions.isNotEmpty
                          ? ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: _modelSuggestions.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: Colors.blueGrey.withValues(alpha: 0.06),
                              ),
                              itemBuilder: (_, i) {
                                final model = _modelSuggestions[i];
                                return Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      _hideFloatingPanel();
                                      _selectModel(model);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            model,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                              height: 1.3,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '已收录到比价库，可直接跨平台比价',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.blueGrey.shade300,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            )
                          : Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _modelController.text.isNotEmpty
                                        ? '当前关键词未命中比价库型号，请换更标准的型号词。'
                                        : '输入型号关键词开始搜索',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (_modelController.text.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      '例如：AirPods Pro 2、FreeBuds Pro 4、iPhone 16、膳魔师 500ML',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideFloatingPanel() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _modelController.clear();
    setState(() => _modelSuggestions = []);
  }

  Future<void> _loadModelSuggestions() async {
    final item = _currentItem;
    if (item == null) return;

    setState(() => _isLoadingModels = true);
    try {
      final suggestions = await _apiService.listPriceCompareModels(category: item.category);
      if (mounted) {
        setState(() {
          _modelSuggestions = suggestions;
          _isLoadingModels = false;
        });
        _overlayEntry?.markNeedsBuild();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingModels = false);
        _overlayEntry?.markNeedsBuild();
      }
    }
  }

  Future<void> _onModelTextChanged(String query) async {
    final item = _currentItem;
    if (item == null) return;

    // Show panel if not yet visible
    if (_overlayEntry == null) _showFloatingPanel();

    setState(() => _isLoadingModels = true);
    _overlayEntry?.markNeedsBuild();
    try {
      final suggestions = query.trim().isEmpty
          ? await _apiService.listPriceCompareModels(category: item.category)
          : await _apiService.suggestModels(query, category: item.category);
      if (mounted) {
        setState(() {
          _modelSuggestions = suggestions;
          _isLoadingModels = false;
        });
        _overlayEntry?.markNeedsBuild();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingModels = false);
        _overlayEntry?.markNeedsBuild();
      }
    }
  }

  void _openModelSearch() {
    final item = _currentItem;
    if (item == null) return;
    if (_useFullScreenSearch) {
      // Mode A: Hero-animated full-screen search page
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 350),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (context, animation, secondaryAnimation) => ModelSearchScreen(
            heroTag: _pillHeroTag,
            category: item.category,
            brand: _currentBrand,
            apiService: _apiService,
            onSelected: _selectModel,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } else {
      // Mode B: Overlay floating panel
      _modelFocusNode.requestFocus();
      if (_overlayEntry == null) {
        _showFloatingPanel();
        _loadModelSuggestions();
      }
    }
  }

  Widget _buildPillWidget() {
    final pillContent = ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.30),
              width: 1,
            ),
          ),
          child: _useFullScreenSearch
              ? GestureDetector(
                  onTap: _openModelSearch,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.qr_code_scanner_outlined, size: 14, color: Colors.white.withValues(alpha: 0.85)),
                        const SizedBox(width: 7),
                        Text(
                          '知道具体型号？输入后直接比价',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.90),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right_rounded, size: 14, color: Colors.white.withValues(alpha: 0.60)),
                      ],
                    ),
                  ),
                )
              : TextField(
                  controller: _modelController,
                  focusNode: _modelFocusNode,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.90),
                  ),
                  decoration: InputDecoration(
                    hintText: '⌘ 知道具体型号？输入后直接比价',
                    hintStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.90),
                    ),
                    prefixIcon: Icon(
                      Icons.qr_code_scanner_outlined,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                    suffixIcon: Icon(
                      Icons.chevron_right_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.60),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onChanged: _onModelTextChanged,
                ),
        ),
      ),
    );

    if (_useFullScreenSearch) {
      // Mode A: Wrap with Hero for animated transition
      return Hero(
        tag: _pillHeroTag,
        child: Material(
          color: Colors.transparent,
          child: pillContent,
        ),
      );
    } else {
      // Mode B: Wrap with CompositedTransformTarget for Overlay anchor
      return CompositedTransformTarget(
        link: _layerLink,
        child: pillContent,
      );
    }
  }

  void _selectModel(String model) {
    final item = _currentItem;
    if (item == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PriceCompareScreen(
          category: item.category,
          brand: _currentBrand,
          model: model,
        ),
      ),
    );
  }

  Future<void> _recognizeProduct() async {
    // Dev shortcut: inject mock state immediately, skip API
    if (widget.useMockData) {
      final mockItem = RecognizedItem(
        category: '保温杯',
        brand: 'Stanley',
        color: '绿色',
        hasSpecificModel: false,
        attributes: const {'style': '简约'},
      );
      final mockCards = [
        ActionCard(action: 'sort_by_price', label: '同类商品比价', emoji: '💰'),
        ActionCard(action: 'filter_official', label: '只看官方旗舰店', emoji: '✅'),
        ActionCard(action: 'similar_style', label: '相似商品推荐', emoji: '🔍'),
        ActionCard(action: 'price_history', label: '历史价格走势', emoji: '📈'),
      ];
      setState(() {
        _state = RecognitionAmbiguous(item: mockItem, actionCards: mockCards);
      });
      return;
    }

    setState(() {
      _state = RecognitionLoading();
      _editedBrand = null;
      _editedColor = null;
      _editedStyle = null;
    });

    try {
      final json = await _apiService.recognizeProduct(File(widget.imagePath));
      if (!mounted) return;

      final item = RecognizedItem.fromJson(json);

      if (item.hasSpecificModel) {
        setState(() => _state = RecognitionSuccess(item));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PriceCompareScreen(
              category: item.category,
              brand: item.brand,
              model: item.model,
            ),
          ),
        );
      } else {
        final actionCards = (json['action_cards'] as List<dynamic>? ?? [])
            .map((c) => ActionCard.fromJson(c as Map<String, dynamic>))
            .toList();
        setState(() {
          _state = RecognitionAmbiguous(item: item, actionCards: actionCards);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _state = RecognitionError(e.toString()));
    }
  }

  RecognizedItem? get _currentItem => switch (_state) {
        RecognitionAmbiguous(:final item) => item,
        RecognitionSuccess(:final item) => item,
        _ => null,
      };

  String get _currentBrand => _editedBrand ?? _currentItem?.displayBrand ?? '';
  String get _currentColor => _editedColor ?? _currentItem?.displayColor ?? '';
  String get _currentStyle => _editedStyle ?? _currentItem?.displayStyle ?? '';

  void _startInlineEdit(String key, String currentValue) {
    _inlineEditController.text = currentValue;
    _inlineEditController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: currentValue.length,
    );
    setState(() => _editingKey = key);
    WidgetsBinding.instance.addPostFrameCallback((_) => _inlineEditFocus.requestFocus());
  }

  void _commitInlineEdit(String field, String key, String oldValue) {
    final newValue = _inlineEditController.text.trim();
    setState(() => _editingKey = null);
    if (newValue.isNotEmpty && newValue != oldValue) {
      setState(() {
        if (key == 'brand') _editedBrand = newValue;
        if (key == 'color') _editedColor = newValue;
        if (key == 'style') _editedStyle = newValue;
      });
    }
  }

  String? get _preferenceHint {
    final hints = <String>[
      if (_editedBrand != null && _editedBrand!.isNotEmpty) '品牌：$_editedBrand',
      if (_editedColor != null && _editedColor!.isNotEmpty) '颜色：$_editedColor',
      if (_editedStyle != null && _editedStyle!.isNotEmpty) '风格：$_editedStyle',
    ];
    return hints.isEmpty ? null : hints.join('、');
  }

  static const _priceHistoryCategories = {
    '手机', '智能手机', '耳机', '真无线蓝牙耳机', '蓝牙耳机', '有线耳机',
    '电脑', '笔记本', '笔记本电脑', '平板', '平板电脑',
    '电脑外设', '键盘', '鼠标', '显示器', '音箱', '摄像头',
    '数码', '相机', '数码相机', '摄像机',
  };

  static bool _isPriceHistoryCategory(String category) {
    final lower = category.toLowerCase();
    return _priceHistoryCategories.any(
      (c) => lower.contains(c.toLowerCase()) || c.toLowerCase().contains(lower),
    );
  }

  List<ActionCard> _filterActionCards(String category, List<ActionCard> cards) {
    if (_isPriceHistoryCategory(category)) return cards;
    return cards.where((c) => c.action != 'price_history').toList();
  }

  double _estimateMockPrice(RecognizedItem item) {
    final category = item.category.toLowerCase();
    if (category.contains('手机') || category.contains('phone')) return 2999.0;
    if (category.contains('耳机') || category.contains('earphone') || category.contains('airpod')) return 699.0;
    if (category.contains('笔记本') || category.contains('laptop')) return 5999.0;
    if (category.contains('平板') || category.contains('tablet')) return 2499.0;
    if (category.contains('键盘')) return 399.0;
    if (category.contains('鼠标')) return 199.0;
    if (category.contains('显示器')) return 1499.0;
    if (category.contains('相机') || category.contains('camera')) return 3999.0;
    return 999.0;
  }

  void _onActionCardTap(ActionCard card) {
    final item = _currentItem;
    if (item == null) return;

    final keywords = [item.category, ...card.keywordsAppend];
    final brand = _currentBrand.isNotEmpty ? _currentBrand : null;
    final color = _currentColor.isNotEmpty ? _currentColor : null;
    final hint = _preferenceHint;

    switch (card.action) {
      case 'sort_by_price':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductListScreen(
              category: item.category,
              brand: brand,
              color: color,
              keywords: keywords,
              sortBy: 'price_asc',
              action: card.action,
              preferenceChange: hint,
            ),
          ),
        );
      case 'filter_official':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductListScreen(
              category: item.category,
              brand: brand,
              color: color,
              keywords: keywords,
              shopType: '官方旗舰店',
              action: card.action,
              preferenceChange: hint,
            ),
          ),
        );
      case 'similar_style':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductListScreen(
              category: item.category,
              brand: brand,
              color: color,
              keywords: keywords,
              action: card.action,
              preferenceChange: hint,
            ),
          ),
        );
      case 'price_history':
        final mockPrice = _estimateMockPrice(item);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PriceHistoryScreen(
              productName: item.displayName,
              currentPrice: mockPrice,
            ),
          ),
        );
      default:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductListScreen(
              category: item.category,
              brand: brand,
              color: color,
              keywords: keywords,
              action: card.action,
              preferenceChange: hint,
            ),
          ),
        );
    }
  }

  void _viewAllProducts() {
    final item = _currentItem;
    if (item == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductListScreen(
          category: item.category,
          brand: _currentBrand.isNotEmpty ? _currentBrand : null,
          keywords: [item.category],
          preferenceChange: _preferenceHint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLoading = _state is RecognitionLoading;

    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFEAF1FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('识别结果'),
      ),
      body: switch (_state) {
        RecognitionError(:final message) => LiquidGlassBackground(
            child: _buildErrorBody(message, colorScheme),
          ),
        _ => LiquidGlassBackground(
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              GlassCard(
                                padding: EdgeInsets.zero,
                                borderRadius: BorderRadius.circular(20),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: LaserScanOverlay(
                                    isScanning: isLoading,
                                    child: widget.useMockData
                                        ? Image.network(
                                            'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=800&q=80',
                                            height: 220,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            loadingBuilder: (_, child, progress) => progress == null
                                                ? child
                                                : Container(
                                                    height: 220,
                                                    color: Colors.blueGrey.shade100,
                                                    child: const Center(child: CircularProgressIndicator()),
                                                  ),
                                            errorBuilder: (context, error, stackTrace) => Container(
                                              height: 220,
                                              color: Colors.blueGrey.shade100,
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.image_outlined, size: 48, color: Colors.blueGrey.shade300),
                                                  const SizedBox(height: 8),
                                                  Text('Mock 图片（需网络）', style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 12)),
                                                ],
                                              ),
                                            ),
                                          )
                                        : Image.file(
                                            File(widget.imagePath),
                                            height: 220,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                              ),
                              if (_state is RecognitionAmbiguous)
                                Positioned(
                                  left: 12,
                                  right: 12,
                                  bottom: 12,
                                  child: _buildPillWidget(),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 420),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) => FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.06),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            ),
                            child: switch (_state) {
                              RecognitionLoading() => _buildSkeletonLoading(
                                  key: const ValueKey('skeleton'),
                                  theme: theme,
                                ),
                              RecognitionAmbiguous(:final item, :final actionCards) =>
                                _buildAmbiguousResult(
                                  key: const ValueKey('ambiguous'),
                                  item: item,
                                  actionCards: _filterActionCards(item.category, actionCards),
                                  theme: theme,
                                  colorScheme: colorScheme,
                                  useBentoLayout: _useBentoLayout,
                                ),
                              _ => _buildSkeletonLoading(
                                  key: const ValueKey('skeleton_nav'),
                                  theme: theme,
                                ),
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_state is RecognitionAmbiguous) _buildBottomButton(colorScheme),
                ],
              ),
            ),
          ),
      },
    );
  }

  Widget _buildErrorBody(String message, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            GlassButton(
              label: '重试',
              icon: Icons.refresh,
              onPressed: _recognizeProduct,
              filled: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoading({required Key key, required ThemeData theme}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShimmerSkeleton(
          height: 36,
          width: 180,
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        const SizedBox(height: 16),
        Row(
          children: List.generate(
            2,
            (index) => Padding(
              padding: EdgeInsets.only(right: index == 0 ? 8 : 0),
              child: const ShimmerSkeleton(
                height: 32,
                width: 100,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Row(
          children: [
            ShimmerSkeleton(
              height: 20,
              width: 20,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            SizedBox(width: 8),
            ShimmerSkeleton(
              height: 20,
              width: 80,
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(right: index < 2 ? 12 : 0),
              child: const ShimmerSkeleton(
                width: 130,
                height: 100,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Center(
          child: AIRecognitionLoadingIndicator(text: 'AI识别中...'),
        ),
      ],
    );
  }

  Widget _buildAmbiguousResult({
    required Key key,
    required RecognizedItem item,
    required List<ActionCard> actionCards,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required bool useBentoLayout,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.category.isNotEmpty ? item.category : '未知类目',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '可修改标签，帮助优化推荐结果',
          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (_currentBrand.isNotEmpty)
              _editingKey == 'brand'
                  ? _buildInlineEditField('品牌', 'brand', _currentBrand, Icons.loyalty)
                  : GlassChip(
                      onTap: () => _startInlineEdit('brand', _currentBrand),
                      label: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.loyalty, size: 15),
                        const SizedBox(width: 6),
                        Text(_currentBrand),
                      ]),
                    ),
            if (_currentColor.isNotEmpty)
              _editingKey == 'color'
                  ? _buildInlineEditField('颜色', 'color', _currentColor, Icons.palette)
                  : GlassChip(
                      onTap: () => _startInlineEdit('color', _currentColor),
                      label: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.palette, size: 15),
                        const SizedBox(width: 6),
                        Text(_currentColor),
                      ]),
                    ),
            if (_currentStyle.isNotEmpty)
              _editingKey == 'style'
                  ? _buildInlineEditField('风格', 'style', _currentStyle, Icons.style)
                  : GlassChip(
                      onTap: () => _startInlineEdit('style', _currentStyle),
                      label: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.style, size: 15),
                        const SizedBox(width: 6),
                        Text(_currentStyle),
                      ]),
                    ),
          ],
        ),
        const SizedBox(height: 12),
        if (actionCards.isNotEmpty)
          _buildActionCards(actionCards: actionCards, theme: theme, colorScheme: colorScheme, useBentoLayout: useBentoLayout),
      ],
    );
  }

  Widget _buildInlineEditField(String field, String key, String oldValue, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 80, maxWidth: 200),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.60),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.45), width: 1.4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: IntrinsicWidth(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: colorScheme.primary.withValues(alpha: 0.7)),
            const SizedBox(width: 6),
            Flexible(
              child: TextField(
                controller: _inlineEditController,
                focusNode: _inlineEditFocus,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _commitInlineEdit(field, key, oldValue),
                onTapOutside: (_) => _commitInlineEdit(field, key, oldValue),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        child: Center(
          child: OutlinedButton(
            onPressed: _viewAllProducts,
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.primary,
              side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.4), width: 1),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              backgroundColor: Colors.transparent,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('查看全部商品', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionCards({
    required List<ActionCard> actionCards,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required bool useBentoLayout,
  }) {
    if (actionCards.isEmpty) return const SizedBox.shrink();

    if (!useBentoLayout) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.5,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: actionCards.length,
        itemBuilder: (context, index) {
          final card = actionCards[index];
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.2)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _onActionCardTap(card),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(card.emoji, style: const TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    Text(
                      card.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    // Map action types to display properties
    final cardConfigs = {
      'sort_by_price': _BentoCardConfig(
        icon: Icons.compare_arrows_outlined,
        label: '同类商品比价',
        subtitle: '已为您全网实时比价',
        isPrimary: true,
        accentColor: const Color(0xFFFFF8E1),
        iconColor: const Color(0xFFD4A017),
      ),
      'filter_official': _BentoCardConfig(
        icon: Icons.verified_outlined,
        label: '只看官方旗舰店',
        subtitle: '过滤山寨，只显示官方',
        isPrimary: false,
        iconColor: colorScheme.primary,
      ),
      'similar_style': _BentoCardConfig(
        icon: Icons.widgets_outlined,
        label: '相似商品推荐',
        subtitle: '发现更多同类好物',
        isPrimary: false,
        iconColor: colorScheme.primary,
      ),
      'price_history': _BentoCardConfig(
        icon: Icons.show_chart_outlined,
        label: '历史价格走势',
        subtitle: '查看当前是否最低价',
        isPrimary: false,
        isFullWidthBottom: true,
        iconColor: colorScheme.primary,
        showSparkline: true,
      ),
    };

    // Build cards with configs
    final configuredCards = actionCards
        .where((card) => cardConfigs.containsKey(card.action))
        .map((card) => MapEntry(card, cardConfigs[card.action]!))
        .toList();

    if (configuredCards.isEmpty) return const SizedBox.shrink();

    // Separate into: primary, middle-row (2-col), and full-width-bottom (price_history)
    final primaryCards = configuredCards.where((e) => e.value.isPrimary).toList();
    final bottomCards = configuredCards.where((e) => e.value.isFullWidthBottom).toList();
    final midCards = configuredCards
        .where((e) => !e.value.isPrimary && !e.value.isFullWidthBottom)
        .toList();

    return Column(
      children: [
        for (final entry in primaryCards) ...[
          _BentoCard(
            card: entry.key,
            config: entry.value,
            colorScheme: colorScheme,
            onTap: () => _onActionCardTap(entry.key),
          ),
          const SizedBox(height: 12),
        ],
        if (midCards.isNotEmpty) ...[
          Row(
            children: [
              for (int i = 0; i < midCards.length; i++) ...[
                Expanded(
                  child: _BentoCard(
                    card: midCards[i].key,
                    config: midCards[i].value,
                    colorScheme: colorScheme,
                    onTap: () => _onActionCardTap(midCards[i].key),
                  ),
                ),
                if (i < midCards.length - 1) const SizedBox(width: 12),
              ],
            ],
          ),
          const SizedBox(height: 12),
        ],
        for (final entry in bottomCards) ...[
          _BentoCard(
            card: entry.key,
            config: entry.value,
            colorScheme: colorScheme,
            onTap: () => _onActionCardTap(entry.key),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _BentoCardConfig {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final bool isFullWidthBottom;
  final Color? accentColor;
  final Color iconColor;
  final bool showSparkline;
  final String? subtitle;

  const _BentoCardConfig({
    required this.icon,
    required this.label,
    this.isPrimary = false,
    this.isFullWidthBottom = false,
    this.accentColor,
    required this.iconColor,
    this.showSparkline = false,
    this.subtitle,
  });
}

class _BentoCard extends StatelessWidget {
  final ActionCard card;
  final _BentoCardConfig config;
  final ColorScheme colorScheme;
  final VoidCallback onTap;

  const _BentoCard({
    required this.card,
    required this.config,
    required this.colorScheme,
    required this.onTap,
  });

  // Shared card shadow — pure white background + premium weak shadow.
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 20, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
  ];

  @override
  Widget build(BuildContext context) {
    if (config.isPrimary) return _buildPrimaryCard();
    if (config.isFullWidthBottom) return _buildFullWidthCard();
    return _buildSecondaryCard();
  }

  // Primary card: full-width horizontal layout, icon badge on left.
  Widget _buildPrimaryCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: config.iconColor.withValues(alpha: 0.18),
              width: 1,
            ),
            boxShadow: _cardShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: config.iconColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(config.icon, size: 24, color: config.iconColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        config.label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.blueGrey.shade800,
                          height: 1.2,
                        ),
                      ),
                      if (config.subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          config.subtitle!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Colors.blueGrey.shade400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: config.iconColor.withValues(alpha: 0.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Secondary card: square tile, icon top-left, title + subtitle bottom.
  Widget _buildSecondaryCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.blueGrey.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: _cardShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: config.iconColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(config.icon, size: 18, color: config.iconColor),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.blueGrey.shade800,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (config.subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        config.subtitle!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Colors.blueGrey.shade400,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Full-width bottom card: sparkline on right, text on left.
  Widget _buildFullWidthCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.blueGrey.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: _cardShadow,
          ),
          child: SizedBox(
            height: 78,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final sparklineWidth = constraints.maxWidth * 0.52;
                return Stack(
                  children: [
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      width: sparklineWidth,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(20),
                        ),
                        child: CustomPaint(
                          painter: _SparklinePainter(
                            color: colorScheme.primary.withValues(alpha: 0.16),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: config.iconColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(config.icon, size: 18, color: config.iconColor),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                config.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blueGrey.shade800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                config.subtitle ?? '查看价格变化趋势',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.blueGrey.shade400,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final Color color;

  _SparklinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    final points = [0.8, 0.5, 0.65, 0.3, 0.45, 0.6, 0.35, 0.25, 0.4];

    path.moveTo(0, size.height * points[0]);
    for (int i = 1; i < points.length; i++) {
      final x = (size.width / (points.length - 1)) * i;
      final y = size.height * points[i];
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) => old.color != color;
}
