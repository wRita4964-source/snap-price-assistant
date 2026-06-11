import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mobile/utils/image_helper.dart';
import 'package:mobile/widgets/glass_card.dart';
import 'package:mobile/widgets/shimmer_placeholder.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final platform = product['platform']?.toString() ?? '平台';
    final price = (product['price'] as num?)?.toStringAsFixed(2) ?? '--';

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFEAF1FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('商品详情'),
      ),
      body: LiquidGlassBackground(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      CachedNetworkImage(
                        imageUrl: ImageHelper.getProductImageUrl(product),
                        width: double.infinity,
                        height: 320,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const ShimmerPlaceholder(width: double.infinity, height: 320),
                        errorWidget: (context, url, error) => Container(
                          width: double.infinity,
                          height: 320,
                          color: Colors.grey[200],
                          child: Icon(Icons.image_not_supported_outlined, size: 80, color: Colors.grey[400]),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.35)],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name']?.toString() ?? '商品名称',
                                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, height: 1.3),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '¥${(product['price'] as num?)?.toStringAsFixed(2) ?? '--'}',
                                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.red[700]),
                                  ),
                                  const SizedBox(width: 12),
                                  GlassChip(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    label: Text(
                                      product['platform']?.toString() ?? '',
                                      style: TextStyle(fontSize: 12, color: Colors.blue[700], fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.star, size: 16, color: Colors.amber),
                                  Text(' ${ImageHelper.formatRating(product['rating'])} ', style: const TextStyle(fontSize: 13)),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.shopping_bag_outlined, size: 16, color: Colors.grey),
                                  Text(' ${ImageHelper.formatSales(product['sales'])}', style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (product['recommendation_reason'] != null) ...[
                          const SizedBox(height: 12),
                          GlassCard(
                            padding: const EdgeInsets.all(14),
                            backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.10),
                            child: Row(
                              children: [
                                Icon(Icons.auto_awesome, size: 16, color: colorScheme.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    product['recommendation_reason'].toString(),
                                    style: TextStyle(fontSize: 13, color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        _buildAISummary(theme, colorScheme),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 16,
              child: SafeArea(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.70), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 4),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '¥$price',
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.red[700], height: 1.1),
                              ),
                              Text(
                                platform,
                                style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade400, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('去$platform购买'), duration: const Duration(seconds: 2)),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF6D5BFF)]),
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF6D5BFF).withValues(alpha: 0.30),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Text(
                                '去$platform购买',
                                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAISummary(ThemeData theme, ColorScheme colorScheme) {
    final shopType = product['shop_type']?.toString() ?? '';
    final rating = double.tryParse('${product['rating']}') ?? 0;
    final category = product['category']?.toString() ?? '';

    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassSurface(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            margin: EdgeInsets.zero,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.10),
            child: Row(
              children: [
                Icon(Icons.psychology_outlined, size: 18, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text('AI 购买分析', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildAISection(icon: Icons.check_circle_outline, color: Colors.green, title: '适合', items: _generateFits(category)),
                const SizedBox(height: 16),
                _buildAISection(icon: Icons.thumb_up_outlined, color: Colors.blue, title: '优势', items: _generatePros(shopType, rating)),
                const SizedBox(height: 16),
                _buildAISection(icon: Icons.info_outline, color: Colors.orange, title: '注意', items: _generateCons(shopType, rating)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAISection({required IconData icon, required Color color, required String title, required List<String> items}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items
                .map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.only(top: 6, right: 8),
                            decoration: BoxDecoration(color: color.withValues(alpha: 0.7), shape: BoxShape.circle),
                          ),
                          Expanded(child: Text(item, style: const TextStyle(fontSize: 13, height: 1.5))),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  List<String> _generatePros(String shopType, double rating) {
    final pros = <String>[];
    if (shopType == '官方旗舰店') { pros.add('官方渠道，正品保障'); }
    if (rating >= 4.8) {
      pros.add('用户评分极高，口碑出色');
    } else if (rating >= 4.5) {
      pros.add('评分优秀，品质可靠');
    }
    if (pros.isEmpty) { pros.add('综合表现均衡'); }
    return pros;
  }

  List<String> _generateFits(String category) {
    final fits = <String>{};
    final c = category.toLowerCase();
    if (c.contains('鼠标') || c.contains('键盘')) fits.addAll(['日常办公', '长时间使用']);
    if (c.contains('耳机')) fits.addAll(['通勤途中', '专注工作', '学生党']);
    if (c.contains('手机')) fits.addAll(['日常使用', '追求性能']);
    if (c.contains('鞋')) fits.addAll(['日常穿搭', '运动锻炼']);
    if (c.contains('保温杯')) fits.addAll(['上班族', '户外运动']);
    if (c.contains('衣') || c.contains('t恤')) fits.addAll(['日常休闲', '运动健身']);
    if (fits.isEmpty) fits.addAll(['日常使用', '追求品质']);
    return fits.take(2).toList();
  }

  List<String> _generateCons(String shopType, double rating) {
    final cons = <String>[];
    if (shopType != '官方旗舰店') cons.add('非官方渠道，建议核实来源');
    if (rating < 4.5) cons.add('评分中等，可参考评论后决策');
    if (cons.isEmpty) cons.add('暂无明显注意事项');
    return cons;
  }
}
