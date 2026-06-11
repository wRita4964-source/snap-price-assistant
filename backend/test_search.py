import sys
sys.path.insert(0, '.')

from app.services.product_service import product_service

print('=== 测试1: 单个关键词"无线鼠标" ===')
result1 = product_service.search_products(['无线鼠标'], {})
print(f'结果: {result1["total"]}条商品')

print('\n=== 测试2: 两个关键词["无线鼠标", "淡奶绿色"] ===')
result2 = product_service.search_products(['无线鼠标', '淡奶绿色'], {})
print(f'结果: {result2["total"]}条商品')

print('\n=== 测试3: 两个关键词["无线鼠标", "黑色"] ===')
result3 = product_service.search_products(['无线鼠标', '黑色'], {})
print(f'结果: {result3["total"]}条商品')

print('\n=== 查看前3条无线鼠标商品的颜色 ===')
import json
with open('data/products.json', 'r', encoding='utf-8') as f:
    products = json.load(f)
mice = [p for p in products if p.get('category') == '无线鼠标'][:3]
for m in mice:
    print(f"{m['name']} - 颜色: {m['color']}")
