import json
import math
import random
from pathlib import Path

OUTPUT_PATH = Path(r"d:\Dev\products\snap-price-shopping-assistant\backend\data\price_compare_products.json")
PLATFORMS = ["京东", "淘宝", "拼多多", "唯品会"]
PLATFORM_FACTORS = {
    "京东": 1.00,
    "淘宝": 0.96,
    "拼多多": 0.90,
    "唯品会": 0.94,
}
SHOP_TYPES = {
    "京东": "官方旗舰店",
    "淘宝": "品牌旗舰店",
    "拼多多": "品牌店",
    "唯品会": "品牌特卖",
}
CATEGORY_IMAGES = {
    "耳机": "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=800&q=80",
    "手机": "https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=800&q=80",
    "保温杯": "https://images.unsplash.com/photo-1577937927133-66ef06acdf18?auto=format&fit=crop&w=800&q=80",
    "运动鞋": "https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80",
}

MODELS = {
    "耳机": [
        ("Apple", "AirPods 2", 899),
        ("Apple", "AirPods 3", 1299),
        ("Apple", "AirPods Pro 2", 1899),
        ("华为", "FreeBuds 5", 999),
        ("华为", "FreeBuds Pro 3", 1499),
        ("华为", "FreeBuds Pro 4", 1499),
        ("Sony", "WH-1000XM4", 1899),
        ("Sony", "WH-1000XM5", 2299),
        ("Sony", "WF-1000XM5", 1799),
        ("Bose", "QuietComfort Ultra", 2599),
        ("小米", "Buds 5 Pro", 1299),
        ("小米", "Redmi Buds 5 Pro", 399),
        ("OPPO", "Enco X3", 999),
        ("vivo", "TWS 4", 399),
        ("三星", "Galaxy Buds3 Pro", 1499),
        ("漫步者", "NeoBuds Pro 2", 899),
        ("JBL", "Tour Pro 2", 1599),
        ("Nothing", "Ear (a)", 799),
        ("Beats", "Studio Pro", 2399),
        ("Anker", "Soundcore Liberty 4", 899),
    ],
    "手机": [
        ("Apple", "iPhone 15", 5399),
        ("Apple", "iPhone 15 Pro", 7999),
        ("Apple", "iPhone 16", 5999),
        ("Apple", "iPhone 16 Pro", 7999),
        ("华为", "Mate 60 Pro", 6499),
        ("华为", "Mate 70", 5499),
        ("华为", "Mate 70 Pro", 6499),
        ("华为", "Pura 70", 5499),
        ("华为", "Pura 70 Pro", 6499),
        ("小米", "小米 14", 3999),
        ("小米", "小米 14 Ultra", 6499),
        ("小米", "小米 15", 4499),
        ("Redmi", "Redmi K70", 2499),
        ("Redmi", "Redmi K70 Pro", 3299),
        ("OPPO", "Find X7", 3999),
        ("OPPO", "Find X7 Ultra", 5999),
        ("vivo", "X100", 3999),
        ("vivo", "X100 Pro", 4999),
        ("荣耀", "Magic6", 4399),
        ("一加", "OnePlus 12", 4299),
    ],
    "保温杯": [
        ("膳魔师", "JNL-352 350ML", 179),
        ("膳魔师", "JNL-402 400ML", 189),
        ("膳魔师", "JNL-502 500ML", 219),
        ("膳魔师", "JNI-403 400ML", 199),
        ("膳魔师", "TBBQ-600 600ML", 259),
        ("富光", "WFZ6021 420ML", 99),
        ("富光", "FGA2007 480ML", 119),
        ("富光", "FZ6023 500ML", 129),
        ("希乐", "XB-1738 500ML", 89),
        ("希乐", "XB-1820 700ML", 99),
        ("特美刻", "TOMIC 450ML", 139),
        ("特美刻", "TOMIC 500ML", 149),
        ("Stanley", "Classic 473ML", 299),
        ("Stanley", "Classic 709ML", 339),
        ("Tiger", "MCX-A501 500ML", 269),
        ("Tiger", "MMJ-A481 480ML", 249),
        ("象印", "SM-SF48 480ML", 239),
        ("象印", "SM-SR60 600ML", 259),
        ("LocknLock", "LHC3249 460ML", 109),
        ("乐扣乐扣", "LHC3273 550ML", 119),
    ],
    "运动鞋": [
        ("Nike", "Air Max 270", 799),
        ("Nike", "Air Force 1 '07", 749),
        ("Nike", "Pegasus 40", 899),
        ("Nike", "Vomero 17", 1099),
        ("Nike", "Invincible 3", 1299),
        ("Adidas", "Ultraboost Light", 999),
        ("Adidas", "Superstar", 699),
        ("Adidas", "Stan Smith", 699),
        ("Adidas", "Adizero Boston 12", 1099),
        ("Adidas", "NMD_R1", 899),
        ("New Balance", "574", 699),
        ("New Balance", "327", 799),
        ("New Balance", "530", 799),
        ("New Balance", "1080v13", 1299),
        ("Asics", "GEL-KAYANO 30", 1390),
        ("Asics", "GEL-NIMBUS 26", 1290),
        ("Puma", "RS-X", 799),
        ("Puma", "Suede Classic", 599),
        ("Skechers", "GO RUN Ride 11", 799),
        ("李宁", "超轻 21", 699),
    ],
}


def slugify(text: str) -> str:
    text = text.lower().replace("'", "").replace("(", " ").replace(")", " ")
    cleaned = []
    for ch in text:
        if ch.isalnum() or '\u4e00' <= ch <= '\u9fff':
            cleaned.append(ch)
        else:
            cleaned.append('_')
    result = ''.join(cleaned)
    while '__' in result:
        result = result.replace('__', '_')
    return result.strip('_')


def platform_price(base_price: int, platform: str, salt: int) -> int:
    factor = PLATFORM_FACTORS[platform]
    jitter = 1 + (((salt % 7) - 3) * 0.01)
    return int(round(base_price * factor * jitter))


def rating_for(price: int, platform: str, idx: int) -> float:
    base = 4.7 if price >= 1000 else 4.6
    if platform == '京东':
        base += 0.1
    elif platform == '拼多多':
        base -= 0.1
    return round(min(4.9, max(4.5, base + ((idx % 3) * 0.05))), 1)


def sales_for(price: int, idx: int, platform: str) -> int:
    base = 3000 + idx * 220
    if price < 500:
        base += 2200
    elif price < 1500:
        base += 1200
    if platform == '拼多多':
        base += 800
    if platform == '唯品会':
        base -= 500
    return max(800, base)


def build_name(category: str, brand: str, model: str) -> str:
    suffix = {
        '耳机': '无线蓝牙耳机',
        '手机': '智能手机',
        '保温杯': '不锈钢保温杯',
        '运动鞋': '运动鞋',
    }[category]
    return f'{brand} {model} {suffix}'


def generate_records() -> list[dict]:
    records = []
    for category, models in MODELS.items():
        for idx, (brand, model, base_price) in enumerate(models):
            model_key = slugify(f'{brand}_{model}')
            for platform in PLATFORMS:
                pid = slugify(f'{category}_{brand}_{model}_{platform}')
                price = platform_price(base_price, platform, idx + len(platform))
                record = {
                    'id': pid,
                    'category': category,
                    'brand': brand,
                    'model': model,
                    'model_key': model_key,
                    'platform': platform,
                    'price': price,
                    'rating': rating_for(price, platform, idx),
                    'sales': sales_for(price, idx, platform),
                    'shop_type': SHOP_TYPES[platform],
                    'image_url': CATEGORY_IMAGES[category],
                }
                records.append(record)
    return records


def main() -> None:
    records = generate_records()
    OUTPUT_PATH.write_text(json.dumps(records, ensure_ascii=False, indent=2), encoding='utf-8')
    print(f'generated={len(records)}')
    print(f'output={OUTPUT_PATH}')


if __name__ == '__main__':
    main()
