import json

products = []

platforms = ['京东', '天猫', '拼多多', '抖音']
colors = ['黑色', '白色', '灰色', '蓝色', '红色', '绿色']
shop_types = ['官方旗舰店', '专营店', '普通店铺']

id_counter = 1

# 运动鞋 (30条)
shoe_brands = ['Nike', 'Adidas', 'New Balance', 'Puma', 'Asics', 'Reebok']
shoe_models = ['Air Max 270', 'Air Force 1', 'Ultraboost', '574', 'Suede Classic', 'Gel-Kayano']

for i in range(10):
    brand = shoe_brands[i % len(shoe_brands)]
    model = shoe_models[i % len(shoe_models)]
    color = colors[i % len(colors)]
    base_price = 500 + (i * 50)
    
    for j, platform in enumerate(platforms[:3]):
        price_factor = [1.0, 0.85, 0.75][j]
        
        products.append({
            'id': f'shoe_{id_counter:03d}',
            'name': f'{brand} {model} {color}款运动鞋',
            'category': '运动鞋',
            'brand': brand,
            'color': color,
            'style': '运动休闲',
            'price': round(base_price * price_factor, 2),
            'platform': platform,
            'shop_type': shop_types[j],
            'rating': round(4.5 + (i % 5) * 0.1, 1),
            'sales': 5000 + i * 500,
            'tags': ['正品保证', '包邮'] if j == 0 else ['热销', '好评如潮'],
            'image_url': f'https://example.com/shoes/{id_counter}.jpg'
        })
        id_counter += 1

# 手机 (25条)
phone_brands = ['Apple', '华为', '小米', 'OPPO', 'vivo', '三星']
phone_models = ['iPhone 15', 'Mate 60', '14 Pro', 'Find X7', 'X100', 'Galaxy S24']

for i in range(9):
    brand = phone_brands[i % len(phone_brands)]
    model = phone_models[i % len(phone_models)]
    color = colors[i % len(colors)]
    base_price = 3000 + (i * 500)
    
    platform_count = 3 if i < 8 else 1
    for j, platform in enumerate(platforms[:platform_count]):
        price_factor = [1.0, 0.95, 0.88][j]
        
        products.append({
            'id': f'phone_{id_counter:03d}',
            'name': f'{brand} {model} {color} 256GB',
            'category': '手机',
            'brand': brand,
            'color': color,
            'style': '智能手机',
            'price': round(base_price * price_factor, 2),
            'platform': platform,
            'shop_type': shop_types[j],
            'rating': round(4.6 + (i % 4) * 0.1, 1),
            'sales': 8000 + i * 800,
            'tags': ['5G', '官方正品'] if j == 0 else ['全国联保', '热销'],
            'image_url': f'https://example.com/phones/{id_counter}.jpg'
        })
        id_counter += 1

# T恤/卫衣 (25条)
clothing_brands = ['Nike', 'Adidas', 'Uniqlo', 'Champion', 'Supreme', 'The North Face']
clothing_types = ['圆领T恤', '连帽卫衣', 'POLO衫', '运动卫衣']

for i in range(9):
    brand = clothing_brands[i % len(clothing_brands)]
    ctype = clothing_types[i % len(clothing_types)]
    color = colors[i % len(colors)]
    base_price = 150 + (i * 30)
    
    platform_count = 3 if i < 8 else 1
    for j, platform in enumerate(platforms[:platform_count]):
        price_factor = [1.0, 0.8, 0.65][j]
        
        products.append({
            'id': f'cloth_{id_counter:03d}',
            'name': f'{brand} {ctype} {color} 男女同款',
            'category': 'T恤/卫衣',
            'brand': brand,
            'color': color,
            'style': '休闲运动',
            'price': round(base_price * price_factor, 2),
            'platform': platform,
            'shop_type': shop_types[j],
            'rating': round(4.4 + (i % 6) * 0.1, 1),
            'sales': 12000 + i * 1000,
            'tags': ['纯棉', '透气'] if j == 0 else ['爆款', '包邮'],
            'image_url': f'https://example.com/clothing/{id_counter}.jpg'
        })
        id_counter += 1

# 保温杯 (20条)
cup_brands = ['膳魔师', '象印', '虎牌', '富光', '哈尔斯', '特美刻']

for i in range(7):
    brand = cup_brands[i % len(cup_brands)]
    color = colors[i % len(colors)]
    base_price = 100 + (i * 40)
    
    platform_count = 3 if i < 6 else 2
    for j, platform in enumerate(platforms[:platform_count]):
        price_factor = [1.0, 0.85, 0.7][j]
        
        products.append({
            'id': f'cup_{id_counter:03d}',
            'name': f'{brand} 保温杯 {color} 500ml',
            'category': '保温杯',
            'brand': brand,
            'color': color,
            'style': '便携保温',
            'price': round(base_price * price_factor, 2),
            'platform': platform,
            'shop_type': shop_types[j],
            'rating': round(4.5 + (i % 5) * 0.1, 1),
            'sales': 6000 + i * 600,
            'tags': ['304不锈钢', '24小时保温'] if j == 0 else ['热销', '好评'],
            'image_url': f'https://example.com/cups/{id_counter}.jpg'
        })
        id_counter += 1

# 耳机 (20条)
earphone_brands = ['Apple', 'Sony', 'Bose', '华为', '小米', 'Beats']
earphone_models = ['AirPods Pro', 'WH-1000XM5', 'QC45', 'FreeBuds Pro', 'Buds 4', 'Studio Pro']

for i in range(7):
    brand = earphone_brands[i % len(earphone_brands)]
    model = earphone_models[i % len(earphone_models)]
    color = colors[i % len(colors)]
    base_price = 800 + (i * 200)
    
    platform_count = 3 if i < 6 else 2
    for j, platform in enumerate(platforms[:platform_count]):
        price_factor = [1.0, 0.9, 0.8][j]
        
        products.append({
            'id': f'earphone_{id_counter:03d}',
            'name': f'{brand} {model} {color} 降噪耳机',
            'category': '耳机',
            'brand': brand,
            'color': color,
            'style': '主动降噪',
            'price': round(base_price * price_factor, 2),
            'platform': platform,
            'shop_type': shop_types[j],
            'rating': round(4.6 + (i % 4) * 0.1, 1),
            'sales': 7000 + i * 700,
            'tags': ['降噪', '蓝牙5.0'] if j == 0 else ['热销', '包邮'],
            'image_url': f'https://example.com/earphones/{id_counter}.jpg'
        })
        id_counter += 1

with open('data/products.json', 'w', encoding='utf-8') as f:
    json.dump(products, f, ensure_ascii=False, indent=2)

print(f'成功生成 {len(products)} 条商品数据')
print(f'运动鞋: {len([p for p in products if p["category"] == "运动鞋"])} 条')
print(f'手机: {len([p for p in products if p["category"] == "手机"])} 条')
print(f'T恤/卫衣: {len([p for p in products if p["category"] == "T恤/卫衣"])} 条')
print(f'保温杯: {len([p for p in products if p["category"] == "保温杯"])} 条')
print(f'耳机: {len([p for p in products if p["category"] == "耳机"])} 条')
