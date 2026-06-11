import json

with open('data/products.json', 'r', encoding='utf-8') as f:
    products = json.load(f)

current_count = len(products)
id_counter = current_count + 1

platforms = ['京东', '天猫', '拼多多']
shop_types = ['官方旗舰店', '专营店', '普通店铺']

accessories = [
    ('罗技', 'MX Master 3S 无线鼠标', '无线鼠标', '黑色', 699),
    ('雷蛇', 'Viper V2 Pro 无线鼠标', '无线鼠标', '白色', 699),
    ('罗技', 'G502 HERO 游戏鼠标', '游戏鼠标', '黑色', 399),
    ('微软', 'Surface 精准鼠标', '无线鼠标', '灰色', 499),
    ('小米', '无线鼠标 2', '无线鼠标', '白色', 79),
    ('雷蛇', 'BlackWidow V3 机械键盘', '机械键盘', '黑色', 799),
    ('罗技', 'K380 蓝牙键盘', '蓝牙键盘', '灰色', 249),
]

new_products = []

for i, (brand, model, sub_category, color, base_price) in enumerate(accessories):
    for j, platform in enumerate(platforms):
        price_factor = [1.0, 0.85, 0.7][j]
        new_products.append({
            'id': f'accessory_{id_counter:03d}',
            'name': f'{brand} {model} {color}款',
            'category': '数码配件',
            'brand': brand,
            'color': color,
            'style': sub_category,
            'price': round(base_price * price_factor, 2),
            'platform': platform,
            'shop_type': shop_types[j],
            'rating': round(4.5 + (i % 5) * 0.1, 1),
            'sales': 3000 + i * 400,
            'tags': ['正品保证', '包邮'] if j == 0 else ['热销', '好评'],
            'image_url': f'https://example.com/accessories/{id_counter}.jpg'
        })
        id_counter += 1

products.extend(new_products)

with open('data/products.json', 'w', encoding='utf-8') as f:
    json.dump(products, f, ensure_ascii=False, indent=2)

print(f'Success! Added {len(new_products)} digital accessories')
print(f'Total products: {len(products)}')
accessories_count = len([p for p in products if p['category'] == '数码配件'])
print(f'Digital accessories: {accessories_count}')
