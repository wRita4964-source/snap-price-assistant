import json
import random
import re
from typing import Dict, List

BRAND_ALIASES = {
    'apple': 'Apple',
    '苹果': 'Apple',
    'huawei': '华为',
    '华为': '华为',
    'xiaomi': '小米',
    '小米': '小米',
    'redmi': 'Redmi',
    'oppo': 'OPPO',
    'vivo': 'vivo',
    'sony': 'Sony',
    '索尼': 'Sony',
    'bose': 'Bose',
    '漫步者': '漫步者',
    'edifier': '漫步者',
    'thermos': '膳魔师',
    '膳魔师': '膳魔师',
    '富光': '富光',
    '特美刻': '特美刻',
    '希乐': '希乐',
    'nike': 'Nike',
    '耐克': 'Nike',
    'adidas': 'Adidas',
    '阿迪达斯': 'Adidas',
    'new balance': 'New Balance',
    'nb': 'New Balance',
    'puma': 'Puma',
}

FIRST_TIER = {'蓝牙耳机', '手机', '保温杯'}
SERIES_TERMS = {'AIRPODS', 'FREEBUDS', 'MATE', 'PURA', 'THINKPAD', 'IPHONE', 'REDMI'}
GENERIC_MODEL_TERMS = {
    '耳机', '蓝牙耳机', '无线耳机', '真无线耳机', '主动降噪耳机', '降噪耳机', '运动耳机',
    '保温杯', '不锈钢保温杯', '水杯', '杯子',
    '手机', '智能手机',
}
CATEGORY_STOPWORDS = {
    '蓝牙耳机': ['蓝牙耳机', '无线耳机', '真无线耳机', '主动降噪耳机', '降噪耳机', '运动耳机', '耳机'],
    '保温杯': ['不锈钢保温杯', '保温杯', '水杯', '杯子'],
    '手机': ['智能手机', '手机'],
}
MODEL_PATTERNS = {
    '蓝牙耳机': [
        r'AIRPODS\s+PRO\s*(?:2|2代)?',
        r'FREEBUDS\s*(?:SE\s*2|SE|PRO\s*4|PRO\s*3|PRO\s*2|PRO|\d+)',
        r'WH\s*1000XM\d+',
        r'WF\s*1000XM\d+',
    ],
    '手机': [
        r'IPHONE\s*\d+\s*(?:PRO\s*MAX|PRO|PLUS)?',
        r'MATE\s*\d+\s*(?:PRO|RS|X5)?',
        r'PURA\s*\d+\s*(?:PRO|ULTRA)?',
        r'REDMI\s*TURBO\s*\d+\s*PRO',
        r'小米\s*\d+\s*(?:PRO|ULTRA)?',
    ],
    '保温杯': [
        r'[A-Z]{2,5}\s*\d{2,4}\s*\d+ML',
        r'316L\s*\d+ML',
        r'304\s*\d+ML',
        r'\d+ML',
    ],
}


def load_products(filepath: str) -> List[Dict]:
    with open(filepath, 'r', encoding='utf-8') as f:
        return json.load(f)


def save_products(filepath: str, products: List[Dict]):
    with open(filepath, 'w', encoding='utf-8') as f:
        json.dump(products, f, ensure_ascii=False, indent=2)


def generate_rating(product: Dict) -> float:
    shop_type = product.get('shop_type', '') or ''
    price = float(product.get('price', 0) or 0)
    sales = int(product.get('sales', 0) or 0)
    platform = product.get('platform', '') or ''

    if '官方旗舰店' in shop_type:
        base_min, base_max = 4.6, 4.9
    elif '专营店' in shop_type:
        base_min, base_max = 4.3, 4.7
    else:
        base_min, base_max = 4.0, 4.5

    boost = 0.0
    if price > 1000:
        boost += 0.10
    elif price > 300:
        boost += 0.05
    if sales > 10000:
        boost += 0.15
    elif sales > 5000:
        boost += 0.10
    elif sales > 1000:
        boost += 0.06
    if platform in {'京东', '天猫'}:
        boost += 0.03

    rating = random.uniform(base_min, base_max) + boost
    rating = min(max(rating, 3.8), 5.0)
    return round(rating, 1)


def normalize_text(value: str) -> str:
    text = value.upper()
    replacements = {
        '（': ' ', '）': ' ', '(': ' ', ')': ' ',
        '【': ' ', '】': ' ', '[': ' ', ']': ' ',
        '-': ' ', '_': ' ', '/': ' ',
        '第二代': '2代', '二代': '2代', '第2代': '2代',
        'USB C': 'USB-C', 'TYPE C': 'USB-C',
    }
    for old, new in replacements.items():
        text = text.replace(old, new)
    return re.sub(r'\s+', ' ', text).strip()


def extract_brand(name: str) -> str:
    lowered = name.lower()
    for alias, canonical in sorted(BRAND_ALIASES.items(), key=lambda item: len(item[0]), reverse=True):
        if alias in lowered:
            return canonical
    return ''


def infer_tier_category(name: str, category: str) -> str:
    text = f'{category} {name}'
    normalized = normalize_text(text)
    if any(term in normalized for term in ['AIRPODS', 'FREEBUDS', 'WH 1000XM', 'WF 1000XM', '耳机', '蓝牙']):
        return '蓝牙耳机'
    if any(term in normalized for term in ['IPHONE', 'MATE', 'PURA', 'REDMI', '小米', '手机']):
        return '手机'
    if any(term in normalized for term in ['保温杯', '316L', '304', 'ML', '膳魔师', '富光']):
        return '保温杯'
    return ''


def normalize_model_key(brand: str, model: str) -> str:
    if not model:
        return ''
    base = f'{brand} {model}'.strip().lower()
    base = base.replace('膳魔师', 'thermos')
    base = re.sub(r'[^a-z0-9\u4e00-\u9fa5]+', '_', base)
    return re.sub(r'_+', '_', base).strip('_')


def extract_model_candidate(name: str, brand: str, tier_category: str) -> str:
    text = normalize_text(name)
    if brand:
        text = re.sub(re.escape(brand.upper()), ' ', text, flags=re.IGNORECASE)
    for word in CATEGORY_STOPWORDS.get(tier_category, []):
        text = re.sub(re.escape(word.upper()), ' ', text, flags=re.IGNORECASE)
    text = re.sub(r'\b(官方旗舰店|旗舰店|专营店|自营|适用|通用|新款|升级版|高配版|便携|简约|主动降噪)\b', ' ', text)
    text = re.sub(r'\b(黑色|白色|银色|灰色|蓝色|粉色|紫色|亮面黑色|浅蓝色)\b', ' ', text)
    text = re.sub(r'\s+', ' ', text).strip()

    for pattern in MODEL_PATTERNS.get(tier_category, []):
        match = re.search(pattern, text, flags=re.IGNORECASE)
        if match:
            return re.sub(r'\s+', ' ', match.group(0)).strip()

    tokens = [token for token in text.split() if token]
    return ' '.join(tokens[:5]).strip()


def is_valid_model(name: str, brand: str, tier_category: str, model: str) -> bool:
    if not model or tier_category not in FIRST_TIER:
        return False

    model_norm = normalize_text(model)
    name_norm = normalize_text(name)
    generic_norms = {normalize_text(term) for term in GENERIC_MODEL_TERMS}
    token_count = len([token for token in model_norm.split() if token])

    if model_norm == name_norm or model_norm in generic_norms:
        return False
    if token_count < 1 or token_count > 5:
        return False

    has_digit = bool(re.search(r'\d', model_norm))
    has_capacity = bool(re.search(r'\d+\s*(ML|G|GB)', model_norm, flags=re.IGNORECASE))
    has_series = any(term in model_norm for term in SERIES_TERMS)

    if not (has_digit or has_capacity or has_series):
        return False

    if tier_category == '蓝牙耳机':
        return has_digit or has_series
    if tier_category == '手机':
        return has_digit or has_series or has_capacity
    if tier_category == '保温杯':
        return has_capacity or '316L' in model_norm or '304' in model_norm
    return False


def process_products():
    random.seed(42)

    print('Loading products...')
    products = load_products('data/products.json')
    print(f'Total products: {len(products)}')

    rating_filled = 0
    rating_existing = 0
    sales_missing = 0
    brand_filled = 0
    model_candidate_filled = 0
    valid_model_filled = 0
    model_key_filled = 0
    first_tier_counter = {key: 0 for key in FIRST_TIER}
    valid_tier_counter = {key: 0 for key in FIRST_TIER}

    for product in products:
        if product.get('sales') is None:
            sales_missing += 1
            product['sales'] = 0
        if product.get('rating') is None:
            product['rating'] = generate_rating(product)
            rating_filled += 1
        else:
            rating_existing += 1

        name = str(product.get('name', '') or '')
        category = str(product.get('category', '') or '')
        brand = extract_brand(name)
        tier_category = infer_tier_category(name, category)
        if tier_category:
            first_tier_counter[tier_category] += 1

        model_candidate = extract_model_candidate(name, brand, tier_category) if tier_category else ''
        valid_model = model_candidate if is_valid_model(name, brand, tier_category, model_candidate) else ''
        model_key = normalize_model_key(brand, valid_model)

        product['brand'] = brand
        product['normalized_brand'] = brand.lower() if brand else ''
        product['tier_category'] = tier_category
        product['model_candidate'] = model_candidate
        product['model'] = valid_model
        product['model_key'] = model_key
        product['is_valid_model'] = bool(valid_model)

        if brand:
            brand_filled += 1
        if model_candidate:
            model_candidate_filled += 1
        if valid_model:
            valid_model_filled += 1
            valid_tier_counter[tier_category] += 1
        if model_key:
            model_key_filled += 1

    print('\nData quality report:')
    print(f'  Products total: {len(products)}')
    print(f'  Ratings filled: {rating_filled}')
    print(f'  Ratings already existed: {rating_existing}')
    print(f'  Sales fixed to 0: {sales_missing}')
    print(f'  Brands filled: {brand_filled}')
    print(f'  Model candidates filled: {model_candidate_filled}')
    print(f'  Valid models filled: {valid_model_filled}')
    print(f'  Model keys filled: {model_key_filled}')
    print(f'  First-tier counts: {first_tier_counter}')
    print(f'  Valid first-tier counts: {valid_tier_counter}')
    print(f'  Brand coverage after fix: {sum(1 for p in products if p.get("brand"))}')
    print(f'  Valid model coverage after fix: {sum(1 for p in products if p.get("is_valid_model"))}')
    print(f'  Model key coverage after fix: {sum(1 for p in products if p.get("model_key"))}')

    save_products('data/products.json', products)
    print('\nDone!')


if __name__ == '__main__':
    process_products()
