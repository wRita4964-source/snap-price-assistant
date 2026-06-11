import json

# 使用 picsum.photos（国内可访问的随机图片服务），按类目固定seed
# seed固定后同一类目永远返回同一张图
category_images = {
    "运动鞋": "https://picsum.photos/seed/sneaker/400/400",
    "手机": "https://picsum.photos/seed/phone/400/400",
    "T恤/卫衣": "https://picsum.photos/seed/cloth/400/400",
    "保温杯": "https://picsum.photos/seed/cup/400/400",
    "耳机": "https://picsum.photos/seed/earphone/400/400",
    "无线鼠标": "https://picsum.photos/seed/mouse/400/400",
}

with open('data/products.json', 'r', encoding='utf-8') as f:
    products = json.load(f)

updated_count = 0
for product in products:
    category = product.get('category', '')
    if category in category_images:
        product['image_url'] = category_images[category]
        updated_count += 1
    else:
        product['image_url'] = "https://picsum.photos/seed/product/400/400"
        updated_count += 1

with open('data/products.json', 'w', encoding='utf-8') as f:
    json.dump(products, f, ensure_ascii=False, indent=2)

print(f"Updated {updated_count} products with picsum.photos URLs")
