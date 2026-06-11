import json, random

random.seed(42)

CATEGORIES = {
    "无线鼠标": {
        "kw": "wireless+mouse",
        "items": [
            ("罗技", "MX Master 3S", "黑色", 650),
            ("罗技", "MX Master 3S", "灰色", 650),
            ("罗技", "G502 X Plus", "黑色", 499),
            ("雷蛇", "Viper V2 Pro", "黑色", 849),
            ("雷蛇", "Viper V2 Pro", "白色", 849),
            ("雷蛇", "Basilisk V3 Pro", "黑色", 649),
            ("微软", "Arc Mouse", "黑色", 399),
            ("微软", "Surface 精准鼠标", "灰色", 469),
            ("小米", "无线鼠标 2", "白色", 69),
            ("小米", "无线鼠标 3", "黑色", 89),
            ("联想", "ThinkPad 蓝牙鼠标", "黑色", 139),
            ("戴尔", "MS5320W 无线鼠标", "灰色", 189),
            ("赛睿", "Rival 3 Wireless", "黑色", 299),
            ("双飞燕", "G7-600NX 无线鼠标", "黑色", 79),
            ("雷柏", "MT750S 多模鼠标", "黑色", 199),
        ],
    },
    "蓝牙耳机": {
        "kw": "bluetooth+earphones",
        "items": [
            ("Apple", "AirPods Pro 2", "白色", 1799),
            ("Apple", "AirPods 3", "白色", 1099),
            ("Sony", "WH-1000XM5", "黑色", 2299),
            ("Sony", "WF-1000XM5", "黑色", 1499),
            ("Bose", "QuietComfort 45", "黑色", 2299),
            ("华为", "FreeBuds Pro 3", "白色", 1099),
            ("华为", "FreeBuds 5i", "白色", 599),
            ("小米", "Buds 4 Pro", "黑色", 799),
            ("Beats", "Studio Buds+", "黑色", 1099),
            ("三星", "Galaxy Buds2 Pro", "白色", 1199),
            ("OPPO", "Enco X2", "白色", 799),
            ("漫步者", "TWS NB2 Pro", "黑色", 399),
            ("JBL", "Live Pro 2 TWS", "黑色", 799),
            ("1MORE", "EVO ANC", "白色", 599),
            ("荣耀", "Earbuds 3 Pro", "冰川蓝", 799),
        ],
    },
    "运动鞋": {
        "kw": "sneakers",
        "items": [
            ("Nike", "Air Max 270", "黑色", 1099),
            ("Nike", "Air Force 1", "白色", 799),
            ("Nike", "Air Zoom Pegasus 40", "黑色", 899),
            ("Adidas", "Ultraboost 22", "黑色", 1299),
            ("Adidas", "Stan Smith", "白色", 699),
            ("New Balance", "574", "灰色", 599),
            ("New Balance", "993", "灰色", 1499),
            ("ASICS", "Gel-Kayano 29", "蓝色", 1099),
            ("Puma", "Suede Classic", "黑色", 449),
            ("Converse", "Chuck Taylor All Star", "白色", 399),
            ("Vans", "Old Skool", "黑白", 499),
            ("李宁", "韦德之道 9", "黑色", 849),
            ("安踏", "KT8", "黑色", 799),
            ("Skechers", "D lites", "黑白", 499),
            ("Reebok", "Nano X3", "黑色", 799),
        ],
    },
    "手机": {
        "kw": "smartphone",
        "items": [
            ("Apple", "iPhone 15 Pro 256GB", "黑色钛", 7999),
            ("Apple", "iPhone 15 128GB", "粉色", 5999),
            ("华为", "Mate 60 Pro 256GB", "雅川黑", 6999),
            ("华为", "nova 12 Pro 256GB", "白色", 3499),
            ("小米", "14 Pro 256GB", "黑色", 4999),
            ("小米", "13 256GB", "白色", 3299),
            ("OPPO", "Find X7 Ultra 256GB", "银月", 5999),
            ("vivo", "X100 Pro 256GB", "星迹蓝", 4999),
            ("三星", "Galaxy S24 Ultra 256GB", "钛黑", 9699),
            ("荣耀", "Magic6 Pro 256GB", "青黛", 5699),
            ("一加", "12 256GB", "岩黑", 4299),
            ("红米", "K70 Pro 256GB", "冰河银", 2999),
            ("iQOO", "12 Pro 256GB", "传奇白", 4999),
            ("真我", "GT5 Pro 256GB", "流光银", 3599),
            ("摩托罗拉", "Edge 40 Pro 256GB", "月霜银", 3599),
        ],
    },
    "T恤": {
        "kw": "tshirt+fashion",
        "items": [
            ("Nike", "Dri-FIT 训练短袖", "黑色", 199),
            ("Nike", "Dri-FIT 训练短袖", "白色", 199),
            ("Adidas", "三条杠经典短袖", "黑色", 189),
            ("Adidas", "三条杠经典短袖", "白色", 189),
            ("Uniqlo", "AIRism 凉感T恤", "白色", 79),
            ("Uniqlo", "UT印花圆领T恤", "黑色", 99),
            ("Levi's", "经典LOGO短袖", "白色", 179),
            ("Champion", "Reverse Weave 短袖", "白色", 299),
            ("The North Face", "户外速干短袖", "黑色", 359),
            ("Calvin Klein", "纯棉圆领短袖", "白色", 269),
            ("HLA", "纯棉商务短袖", "白色", 129),
            ("GXG", "修身圆领短袖", "白色", 159),
            ("Polo Ralph Lauren", "经典POLO短袖", "白色", 699),
            ("Lacoste", "鳄鱼POLO短袖", "白色", 790),
            ("MUJI", "有机棉圆领T恤", "白色", 99),
        ],
    },
    "保温杯": {
        "kw": "thermos+bottle",
        "items": [
            ("膳魔师", "JNL-502 500ml", "黑色", 259),
            ("膳魔师", "JNL-502 500ml", "白色", 259),
            ("象印", "SM-SA48 480ml", "黑色", 339),
            ("虎牌", "MMZ-A501 500ml", "白色", 299),
            ("富光", "FGA-5012 500ml", "黑色", 89),
            ("哈尔斯", "LC-500 500ml", "黑色", 79),
            ("小米", "米家保温杯 480ml", "白色", 99),
            ("Contigo", "Autoseal West Loop 470ml", "黑色", 179),
            ("SIGG", "Hot & Cold ONE 500ml", "白色", 279),
            ("Stanley", "Classic Vacuum 470ml", "绿色", 329),
            ("乐扣乐扣", "LHC4140 400ml", "粉色", 119),
            ("苏泊尔", "KC50AK1 500ml", "白色", 139),
            ("特美刻", "Stainless King 470ml", "黑色", 169),
            ("Klean Kanteen", "TKWide 470ml", "黑色", 299),
            ("网易严选", "轻量真空保温杯 500ml", "灰色", 79),
        ],
    },
    "机械键盘": {
        "kw": "mechanical+keyboard",
        "items": [
            ("罗技", "G Pro X TKL", "黑色", 999),
            ("雷蛇", "BlackWidow V4 Pro", "黑色", 1499),
            ("海盗船", "K70 RGB Pro", "黑色", 1199),
            ("Cherry", "MX Board 3.0S", "黑色", 899),
            ("Cherry", "MX Board 3.0S", "白色", 899),
            ("杜伽", "K320 TKL", "白色", 599),
            ("阿米洛", "VA87M", "白色", 699),
            ("HHKB", "Professional Hybrid Type-S", "白色", 2399),
            ("赛睿", "Apex Pro TKL", "黑色", 1599),
            ("雷柏", "V500 PRO 104键", "黑色", 299),
            ("酷冷至尊", "CK721 TKL", "黑色", 899),
            ("高斯", "GS87 TKL", "白色", 799),
            ("IKBC", "C87 TKL", "黑色", 399),
            ("达尔优", "EK925 104键", "黑色", 349),
            ("黑峡谷", "X3 TKL", "白色", 399),
        ],
    },
}

PLATFORMS = [
    ("京东", "官方旗舰店", 1.00),
    ("天猫", "专营店",     0.96),
    ("拼多多", "普通店铺", 0.83),
]

PREFIX = {
    "无线鼠标": "ms",
    "蓝牙耳机": "ep",
    "运动鞋":   "sh",
    "手机":     "ph",
    "T恤":      "ts",
    "保温杯":   "cup",
    "机械键盘": "kb",
}

products = []
pid = 1

for cat, cfg in CATEGORIES.items():
    pre = PREFIX[cat]
    kw  = cfg["kw"]
    for (brand, model, color, base) in cfg["items"]:
        ratings = [round(random.uniform(4.4, 4.9), 1) for _ in range(3)]
        sales   = random.randint(800, 25000)
        for i, (plat, shop, mult) in enumerate(PLATFORMS):
            price = round(base * mult, 2)
            tags  = ["正品保证", "包邮"] if plat == "京东" else ["热销", "好评如潮"]
            products.append({
                "id":         f"{pre}_{pid:03d}",
                "name":       f"{brand} {model}",
                "category":   cat,
                "brand":      brand,
                "color":      color,
                "style":      cat,
                "price":      price,
                "platform":   plat,
                "shop_type":  shop,
                "rating":     ratings[i],
                "sales":      sales,
                "tags":       tags,
                "image_url":  f"https://source.unsplash.com/400x400/?{kw}",
            })
            pid += 1

with open("data/products.json", "w", encoding="utf-8") as f:
    json.dump(products, f, ensure_ascii=False, indent=2)

from collections import Counter
counts = Counter(p["category"] for p in products)
print(f"Total: {len(products)} products")
for cat, n in counts.items():
    print(f"  {cat}: {n}")
