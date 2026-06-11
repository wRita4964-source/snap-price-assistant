import sys
sys.path.insert(0, '.')

from app.services.product_service import product_service

keywords = ['无线鼠标', '办公静音鼠标', '便携鼠标', '家用鼠标', '轻量化鼠标']

print(f'=== 测试搜索关键词: {keywords} ===')
result = product_service.search_products(keywords, {})
print(f'返回商品数: {result["total"]}')

if result["total"] == 0:
    print('\n=== 诊断：为什么返回0条？===')
    print('可能原因：关键词太多，匹配门槛过高')
    
    print('\n=== 测试单个关键词"无线鼠标" ===')
    result2 = product_service.search_products(['无线鼠标'], {})
    print(f'返回商品数: {result2["total"]}')
    if result2["total"] > 0:
        print(f'第一条: {result2["items"][0]["name"]}')
        print(f'类目: {result2["items"][0]["category"]}')
    
    print('\n=== 测试两个关键词["无线鼠标", "办公"] ===')
    result3 = product_service.search_products(['无线鼠标', '办公'], {})
    print(f'返回商品数: {result3["total"]}')
else:
    print(f'前3条商品:')
    for item in result['items'][:3]:
        print(f'  - {item["name"]}')
