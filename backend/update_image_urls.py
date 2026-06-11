import json

SEED_MAP = {
    "无线鼠标": "mouse",
    "蓝牙耳机": "earphone",
    "运动鞋": "sneaker",
    "手机": "phone",
    "T恤": "cloth",
    "保温杯": "cup",
    "机械键盘": "keyboard",
}

with open("data/products.json", "r", encoding="utf-8") as f:
    products = json.load(f)

for p in products:
    cat = p["category"]
    seed = SEED_MAP.get(cat, "product")
    p["image_url"] = f"https://picsum.photos/seed/{seed}/400/400"

with open("data/products.json", "w", encoding="utf-8") as f:
    json.dump(products, f, ensure_ascii=False, indent=2)

print(f"Updated {len(products)} products with picsum.photos URLs")
