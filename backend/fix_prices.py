import json

with open('data/products.json', 'r', encoding='utf-8') as f:
    products = json.load(f)

fixed_count = 0
for product in products:
    price = product.get('price', 0)
    if price < 0:
        brand = product.get('brand', '')
        if brand == '小米':
            product['price'] = round(79 + abs(price) % 50, 2)
        elif brand == '罗技':
            if 'MX Master' in product.get('name', ''):
                product['price'] = round(499 + abs(price) % 200, 2)
            elif 'G502' in product.get('name', ''):
                product['price'] = round(299 + abs(price) % 100, 2)
            elif 'K380' in product.get('name', ''):
                product['price'] = round(199 + abs(price) % 50, 2)
            else:
                product['price'] = round(299 + abs(price) % 200, 2)
        elif brand == '雷蛇':
            product['price'] = round(399 + abs(price) % 300, 2)
        elif brand == '微软':
            product['price'] = round(349 + abs(price) % 150, 2)
        else:
            product['price'] = round(199 + abs(price) % 300, 2)
        fixed_count += 1
        print(f"Fixed: {product['name']} -> {product['price']}")

with open('data/products.json', 'w', encoding='utf-8') as f:
    json.dump(products, f, ensure_ascii=False, indent=2)

print(f"\nTotal fixed: {fixed_count} products")
