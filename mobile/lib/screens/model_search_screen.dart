import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile/services/api_service.dart';
import 'package:mobile/widgets/glass_card.dart';

class ModelSearchScreen extends StatefulWidget {
  final String heroTag;
  final String category;
  final String brand;
  final ApiService apiService;
  final Function(String model) onSelected;

  const ModelSearchScreen({
    super.key,
    required this.heroTag,
    required this.category,
    required this.brand,
    required this.apiService,
    required this.onSelected,
  });

  @override
  State<ModelSearchScreen> createState() => _ModelSearchScreenState();
}

class _ModelSearchScreenState extends State<ModelSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<String> _suggestions = [];
  bool _isLoading = false;
  String? _clipboardText;

  @override
  void initState() {
    super.initState();
    _loadClipboard();
    _loadInitialSuggestions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadClipboard() async {
    try {
      final data = await Clipboard.getData('text/plain');
      final text = data?.text?.trim();
      if (text != null && text.isNotEmpty && text.length <= 60 && !text.contains('\n')) {
        setState(() => _clipboardText = text);
      }
    } catch (_) {}
  }

  Future<void> _loadInitialSuggestions() async {
    setState(() => _isLoading = true);
    try {
      final suggestions = await widget.apiService.listPriceCompareModels(category: widget.category);
      if (mounted) {
        setState(() {
          _suggestions = suggestions;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onTextChanged(String query) async {
    setState(() => _isLoading = true);
    try {
      final suggestions = query.trim().isEmpty
          ? await widget.apiService.listPriceCompareModels(category: widget.category)
          : await widget.apiService.suggestModels(query, category: widget.category);
      if (mounted) {
        setState(() {
          _suggestions = suggestions;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _selectModel(String model) {
    Navigator.pop(context);
    widget.onSelected(model);
  }

  void _pasteFromClipboard() {
    if (_clipboardText != null) {
      _controller.text = _clipboardText!;
      _onTextChanged(_clipboardText!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF1FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('输入品牌型号'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: LiquidGlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    Hero(
                      tag: widget.heroTag,
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.primary.withValues(alpha: 0.08),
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
                            controller: _controller,
                            focusNode: _focusNode,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                            decoration: InputDecoration(
                              hintText: '如：AirPods Pro 2、Mate 70、膳魔师 500ML',
                              hintStyle: TextStyle(fontSize: 13, color: Colors.blueGrey.shade400),
                              prefixIcon: Icon(Icons.search, size: 20, color: colorScheme.primary.withValues(alpha: 0.6)),
                              suffixIcon: _controller.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 18),
                                      onPressed: () {
                                        _controller.clear();
                                        setState(() => _suggestions = []);
                                        _loadInitialSuggestions();
                                      },
                                    )
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: 0.14)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: 0.14)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: 0.45), width: 1.4),
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            ),
                            onChanged: _onTextChanged,
                            onSubmitted: (value) {
                              if (_suggestions.isNotEmpty) {
                                _selectModel(_suggestions.first);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    if (_clipboardText != null) ...[
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _pasteFromClipboard,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.primary.withValues(alpha: 0.14),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.content_paste_rounded, size: 16, color: colorScheme.primary),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  '从剪贴板粘贴：$_clipboardText',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '仅支持比价库已收录型号，输入型号关键词搜索',
                      style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade400),
                    ),
                  ],
                ),
              ),
              if (_isLoading) LinearProgressIndicator(color: colorScheme.primary),
              Expanded(
                child: _suggestions.isNotEmpty
                    ? ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: _suggestions.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          color: Colors.blueGrey.withValues(alpha: 0.06),
                          indent: 16,
                          endIndent: 16,
                        ),
                        itemBuilder: (_, i) {
                          final model = _suggestions[i];
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _selectModel(model),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_off_rounded, size: 64, color: Colors.blueGrey.shade300),
                              const SizedBox(height: 16),
                              Text(
                                _controller.text.isNotEmpty ? '当前关键词未命中比价库型号' : '输入型号关键词开始搜索',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey[600], fontSize: 13),
                              ),
                              if (_controller.text.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  '例如：AirPods Pro 2、FreeBuds Pro 4、iPhone 16、膳魔师 500ML',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11.5, color: Colors.grey[400]),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
