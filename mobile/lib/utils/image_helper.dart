class ImageHelper {
  // Pre-fetched direct CDN URLs from Unsplash API (images.unsplash.com is accessible in China).
  // Multiple images per category so different products within the same category show variety.
  static const _categoryImages = <String, List<String>>{
    '无线鼠标': [
      'https://images.unsplash.com/photo-1708492671286-8c8bed2e0ed9?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1678380734595-572697e1a2b5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1575543419095-0b090628213f?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
    ],
    '蓝牙耳机': [
      'https://images.unsplash.com/photo-1564647324146-04d3c727d2bc?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1583492207605-884991f34b2b?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1595221785678-1fc839057f3a?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
    ],
    '运动鞋': [
      'https://images.unsplash.com/photo-1561282109-3a8f490997cc?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1563681438829-6e45d295180f?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1674143923040-6ace154438e4?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
    ],
    '手机': [
      'https://images.unsplash.com/photo-1603129468615-8e7831c49f12?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1777028773149-444d101e8e29?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1726836584814-3c279642218b?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
    ],
    'T恤': [
      'https://images.unsplash.com/photo-1661111014885-728bd0ceb40b?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1621951753015-740c699ab970?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1619032561786-ff6c371e0c74?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
    ],
    '保温杯': [
      'https://images.unsplash.com/photo-1606756807090-21e9766b81ed?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1633354557008-3cb5a7391bca?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1625706923936-61c92b262789?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
    ],
    '机械键盘': [
      'https://images.unsplash.com/photo-1651378996006-50d03676bfe8?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1615362209426-0324657375dd?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
      'https://images.unsplash.com/photo-1648726131384-60a83a822afc?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400',
    ],
  };

  static const _fallback = 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400';

  /// Pick one of the pre-fetched URLs for [category], rotating by [index] so
  /// consecutive products in the same category show different images.
  static String getCategoryImageUrl(String category, {int index = 0}) {
    final urls = _categoryImages[category];
    if (urls == null || urls.isEmpty) return _fallback;
    return urls[index % urls.length];
  }

  /// Derive a stable index from the product ID so the same product always gets
  /// the same image, but different products get different ones.
  static String getProductImageUrl(Map<String, dynamic> product) {
    final category = product['category']?.toString() ?? '';
    final id = product['id']?.toString() ?? '';
    // Sum char codes for a cheap, stable hash.
    final index = id.codeUnits.fold(0, (sum, c) => sum + c);
    return getCategoryImageUrl(category, index: index);
  }

  /// Format a sales/count number for compact display.
  /// 12000 → "1.2万"，7600 → "7600"，120000 → "12万"
  static String formatSales(dynamic raw) {
    if (raw == null) return '-';
    final n = raw is num ? raw.toInt() : int.tryParse(raw.toString());
    if (n == null) return '-';
    if (n >= 10000) {
      final wan = n / 10000;
      return wan == wan.truncateToDouble()
          ? '${wan.toInt()}万'
          : '${wan.toStringAsFixed(1)}万';
    }
    return n.toString();
  }

  /// Format a rating value; returns '-' when null or zero.
  static String formatRating(dynamic raw) {
    if (raw == null) return '-';
    final d = raw is num ? raw.toDouble() : double.tryParse(raw.toString());
    if (d == null || d <= 0) return '-';
    return d.toStringAsFixed(1);
  }
}
