import json

with open('data/products.json', 'r', encoding='utf-8') as f:
    products = json.load(f)

updated_count = 0
for product in products:
    if 'mouse_' in product.get('id', ''):
        product['category'] = '无线鼠标'
        updated_count += 1

with open('data/products.json', 'w', encoding='utf-8') as f:
    json.dump(products, f, ensure_ascii=False, indent=2)

print(f'Updated {updated_count} products')
mice = [p for p in products if p['category'] == '无线鼠标']
print(f'Total mouse products: {len(mice)}')
if mice:
    print(f'Sample: {mice[0]["name"]} - category: {mice[0]["category"]}')
