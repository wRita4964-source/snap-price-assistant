sealed class RecognitionState {}

class RecognitionLoading extends RecognitionState {}

class RecognitionSuccess extends RecognitionState {
  final RecognizedItem item;

  RecognitionSuccess(this.item);
}

class RecognitionAmbiguous extends RecognitionState {
  final RecognizedItem item;
  final List<ActionCard> actionCards;

  RecognitionAmbiguous({
    required this.item,
    required this.actionCards,
  });
}

class RecognitionError extends RecognitionState {
  final String message;

  RecognitionError(this.message);
}

class RecognizedItem {
  final String category;
  final String? brand;
  final String? model;
  final String? color;
  final Map<String, dynamic>? attributes;
  final bool hasSpecificModel;

  const RecognizedItem({
    required this.category,
    this.brand,
    this.model,
    this.color,
    this.attributes,
    required this.hasSpecificModel,
  });

  factory RecognizedItem.fromJson(Map<String, dynamic> json) {
    return RecognizedItem(
      category: json['category']?.toString() ?? '',
      brand: _normalizeBrand(json['brand']?.toString()),
      model: json['model']?.toString(),
      color: json['color']?.toString(),
      attributes: json['attributes'] as Map<String, dynamic>?,
      hasSpecificModel: json['has_specific_model'] == true,
    );
  }

  static const _brandAliases = {
    'thermos': '膳魔师',
    'apple': '苹果',
    'nike': '耐克',
    'adidas': '阿迪达斯',
    'samsung': '三星',
    'huawei': '华为',
    'xiaomi': '小米',
    'lenovo': '联想',
    'dell': '戴尔',
    'hp': '惠普',
    'sony': '索尼',
    'canon': '佳能',
    'nikon': '尼康',
    'dyson': '戴森',
    'panasonic': '松下',
    'philips': '飞利浦',
    'midea': '美的',
    'gree': '格力',
    'haier': '海尔',
    'stanley': '史丹利',
    'zojirushi': '象印',
    'tiger': '虎牌',
    'tefal': '特福',
    'bosch': '博世',
    'siemens': '西门子',
    'lg': 'LG',
    'asus': '华硕',
    'acer': '宏碁',
    'msi': '微星',
    'logitech': '罗技',
    'razer': '雷蛇',
    'corsair': '海盗船',
    'anker': '安克',
    'baseus': '倍思',
    'ugreen': '绿联',
  };

  static String? _normalizeBrand(String? brand) {
    if (brand == null) return null;
    final normalized = _brandAliases[brand.toLowerCase()];
    return normalized ?? brand;
  }

  RecognizedItem copyWith({
    String? category,
    String? brand,
    String? model,
    String? color,
    Map<String, dynamic>? attributes,
    bool? hasSpecificModel,
  }) {
    return RecognizedItem(
      category: category ?? this.category,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      color: color ?? this.color,
      attributes: attributes ?? this.attributes,
      hasSpecificModel: hasSpecificModel ?? this.hasSpecificModel,
    );
  }

  String get displayBrand => brand ?? '';
  String get displayColor => color ?? '';
  String get displayStyle => attributes?['style']?.toString() ?? '';
  String get displayName => model ?? brand ?? category;
}

class ActionCard {
  final String action;
  final String label;
  final String emoji;
  final List<String> keywordsAppend;

  const ActionCard({
    required this.action,
    required this.label,
    required this.emoji,
    this.keywordsAppend = const [],
  });

  factory ActionCard.fromJson(Map<String, dynamic> json) {
    return ActionCard(
      action: json['action']?.toString() ?? '',
      label: json['label']?.toString() == '查看同款低价'
          ? '同类商品比价'
          : json['label']?.toString() ?? '',
      emoji: json['emoji']?.toString() ?? '📦',
      keywordsAppend:
          (json['keywords_append'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}
