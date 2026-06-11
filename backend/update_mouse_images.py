import json

# 真实的鼠标商品图片URL (使用 Unsplash 公开图片)
mouse_images = {
    "罗技": "https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=400",
    "雷蛇": "https://images.unsplash.com/photo-1613141411244-0e4f8f7e8f7e?w=400", 
    "微软": "https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=400",
    "小米": "https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?w=400",
}

with open('data/products.json', 'r', encoding='utf-8') as f:
    products = json.load(f)

updated_count = 0
for product in products:
    if product.get('category') == '无线鼠标':
        brand = product.get('brand', '')
        if brand in mouse_images:
            product['image_url'] = mouse_images[brand]
            updated_count += 1
        else:
            product['image_url'] = "https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=400"
            updated_count += 1

with open('data/products.json', 'w', encoding='utf-8') as f:
    json.dump(products, f, ensure_ascii=False, indent=2)

print(f"已更新 {updated_count} 个无线鼠标商品的图片URL")
