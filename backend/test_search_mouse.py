import sys
sys.path.insert(0, '.')

from app.services.product_service import product_service

print('=== 测试搜索"鼠标"（单字） ===')
result1 = product_service.search_products(['鼠标'], {})
print(f'结果: {result1["total"]}条商品')
if result1["total"] > 0:
    print(f'第一条: {result1["items"][0]["name"]}')

print('\n=== 测试搜索"无线鼠标" ===')
result2 = product_service.search_products(['无线鼠标'], {})
print(f'结果: {result2["total"]}条商品')
if result2["total"] > 0:
    print(f'第一条: {result2["items"][0]["name"]}')

print('\n=== 查看商品数据的category字段 ===')
import json
with open('data/products.json', 'r', encoding='utf-8') as f:
    products = json.load(f)

categories_with_mouse = set()
for p in products:
    if '鼠标' in p.get('name', '') or '鼠标' in p.get('category', ''):
        categories_with_mouse.add(p['category'])

print(f'包含"鼠标"的商品类目: {categories_with_mouse}')
print(f'共有类目: {len(categories_with_mouse)}个')
