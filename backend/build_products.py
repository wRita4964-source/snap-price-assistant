import json
import re
from pathlib import Path
from collections import Counter

DATA_DIR = Path(__file__).parent / "data"

CATEGORY_ALIAS = {
    "t恤": "T恤/卫衣", "t 恤": "T恤/卫衣", "T恤": "T恤/卫衣", "T 恤": "T恤/卫衣",
    "连衣裙": "连衣裙", "女装": "连衣裙", "连衣裙套装": "连衣裙",
    "蓝牙耳机": "蓝牙耳机", "耳机": "蓝牙耳机",
    "机械键盘": "机械键盘", "键盘": "机械键盘",
    "无线鼠标": "无线鼠标", "鼠标": "无线鼠标", "办公无线鼠标": "无线鼠标",
    "4k显示器": "显示器", "4K显示器": "显示器", "显示器": "显示器",
    "手机": "手机", "5g智能手机": "手机", "5G智能手机": "手机",
    "充电宝": "充电宝", "快充充电宝": "充电宝",
    "保温杯": "保温杯", "不锈钢保温杯": "保温杯", "316不锈钢保温杯": "保温杯",
    "床上用品": "床上四件套", "四件套": "床上四件套", "床上四件套": "床上四件套",
    "收纳箱": "收纳箱",
    "补水面膜": "面膜", "面膜": "面膜",
    "洗发水": "洗发水", "瓶装洗发水": "洗发水",
    "剃须刀": "剃须刀", "电动剃须刀": "剃须刀",
    "运动鞋": "运动鞋", "男士跑步运动鞋": "运动鞋", "小白鞋": "运动鞋",
    "瑜伽垫": "瑜伽垫",
    "羽毛球拍": "羽毛球拍",
    "坚果零食": "坚果零食", "零食": "坚果零食",
    "瓶装果汁": "果汁饮料", "果汁": "果汁饮料",
    "牛肉": "牛肉", "原切冷冻牛肉": "牛肉",
    "婴幼儿纸尿裤": "纸尿裤", "纸尿裤": "纸尿裤",
    "儿童积木": "儿童积木", "积木": "儿童积木",
    "宝宝配方奶粉": "婴幼儿奶粉", "奶粉": "婴幼儿奶粉",
    "破壁机": "破壁机", "家用破壁机": "破壁机",
    "电风扇": "电风扇", "小型电风扇": "电风扇",
    "空气炸锅": "空气炸锅",
    "畅销文学小说": "图书", "儿童绘本": "图书", "少儿绘本": "图书",
    "中学教辅": "图书", "图书": "图书", "中小学教辅": "图书",
}

PLATFORM_ALIAS = {
    "京东": "京东", "天猫": "天猫", "淘宝": "天猫",
    "拼多多": "拼多多", "唯品会": "唯品会",
}

SHOP_TYPE_ALIAS = {
    "官方旗舰店": "官方旗舰店", "品牌官方旗舰店": "官方旗舰店", "旗舰店": "官方旗舰店",
    "专营店": "专营店", "品牌专营店": "专营店", "服饰专营店": "专营店",
    "女装专营店": "专营店", "官方专营店": "专营店",
    "京东自营": "自营", "京喜自营": "自营",
    "普通店铺": "普通店铺", "休闲小店": "普通店铺",
    "品牌授权店": "品牌授权店",
}

IMAGE_MAP = {
    "T恤/卫衣":   "https://images.unsplash.com/photo-1661111014885-728bd0ceb40b?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "连衣裙":     "https://images.unsplash.com/photo-1619032561786-ff6c371e0c74?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "蓝牙耳机":   "https://images.unsplash.com/photo-1564647324146-04d3c727d2bc?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "机械键盘":   "https://images.unsplash.com/photo-1651378996006-50d03676bfe8?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "无线鼠标":   "https://images.unsplash.com/photo-1708492671286-8c8bed2e0ed9?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "显示器":     "https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "手机":       "https://images.unsplash.com/photo-1603129468615-8e7831c49f12?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "充电宝":     "https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "保温杯":     "https://images.unsplash.com/photo-1606756807090-21e9766b81ed?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "床上四件套": "https://images.unsplash.com/photo-1631049307264-da0ec9d70304?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "收纳箱":     "https://images.unsplash.com/photo-1558618666-fcd25c85cd64?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "面膜":       "https://images.unsplash.com/photo-1556228720-195a672e8a03?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "洗发水":     "https://images.unsplash.com/photo-1585232350483-bf5ca83a5f10?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "剃须刀":     "https://images.unsplash.com/photo-1621607512022-6aecc4fed814?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "运动鞋":     "https://images.unsplash.com/photo-1561282109-3a8f490997cc?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "瑜伽垫":     "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "羽毛球拍":   "https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "坚果零食":   "https://images.unsplash.com/photo-1599599810769-bcde5a160d32?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "果汁饮料":   "https://images.unsplash.com/photo-1622597467836-f3e6707e4d52?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "牛肉":       "https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "纸尿裤":     "https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "儿童积木":   "https://images.unsplash.com/photo-1596461404969-9ae70f2830c1?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "婴幼儿奶粉": "https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "破壁机":     "https://images.unsplash.com/photo-1570222094114-d054a817e56b?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "电风扇":     "https://images.unsplash.com/photo-1559825481-12a05cc00344?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "空气炸锅":   "https://images.unsplash.com/photo-1648727968407-7cba6f581b6f?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
    "图书":       "https://images.unsplash.com/photo-1512820790803-83ca734da794?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400",
}
DEFAULT_IMAGE = "https://images.unsplash.com/photo-1523275335684-37898b6baf30?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=400"

PREFIX_MAP = {
    "T恤/卫衣": "ts", "连衣裙": "dr", "蓝牙耳机": "ep", "机械键盘": "kb",
    "无线鼠标": "ms", "显示器": "mon", "手机": "ph", "充电宝": "pb",
    "保温杯": "cup", "床上四件套": "bed", "收纳箱": "box", "面膜": "mask",
    "洗发水": "shp", "剃须刀": "shv", "运动鞋": "sh", "瑜伽垫": "yoga",
    "羽毛球拍": "bdm", "坚果零食": "nut", "果汁饮料": "juice", "牛肉": "beef",
    "纸尿裤": "diap", "儿童积木": "lego", "婴幼儿奶粉": "milk",
    "破壁机": "blnd", "电风扇": "fan", "空气炸锅": "af", "图书": "book",
}

# Infer category from the source folder name when the parsed category field is garbled
FOLDER_CATEGORY = {
    "01服饰鞋包": None,  # need filename context
    "02数码电子": None,
    "03电脑外设": None,
    "04家居生活": None,
    "05个护美妆": None,
    "06运动户外": None,
    "07食品生鲜": None,
    "08母婴玩具": None,
    "09图书音像": "图书",
    "10家用电器": None,
}

KEYWORD_CATEGORY = {
    "纯棉短袖": "T恤/卫衣", "T恤": "T恤/卫衣",
    "女装连衣裙": "连衣裙", "连衣裙": "连衣裙",
    "小白鞋": "运动鞋",
    "蓝牙耳机": "蓝牙耳机",
    "充电宝": "充电宝",
    "5G智能手机": "手机", "手机": "手机",
    "机械键盘": "机械键盘",
    "无线鼠标": "无线鼠标",
    "4K显示器": "显示器",
    "保温杯": "保温杯",
    "四件套": "床上四件套",
    "收纳箱": "收纳箱",
    "补水面膜": "面膜",
    "洗发水": "洗发水",
    "剃须刀": "剃须刀",
    "跑步运动鞋": "运动鞋",
    "瑜伽垫": "瑜伽垫",
    "羽毛球拍": "羽毛球拍",
    "坚果": "坚果零食",
    "果汁": "果汁饮料",
    "牛肉": "牛肉",
    "纸尿裤": "纸尿裤",
    "积木": "儿童积木",
    "奶粉": "婴幼儿奶粉",
    "破壁机": "破壁机",
    "电风扇": "电风扇",
    "空气炸锅": "空气炸锅",
    "小说": "图书", "绘本": "图书", "教辅": "图书",
}


def looks_like_specs(text: str) -> bool:
    """Return True if the text looks like a specs/description string rather than a category."""
    if len(text) > 12:
        for sep in ("、", ",", "，", "。", "；", ";"):
            if sep in text:
                return True
    return False


def infer_category_from_path(fpath: Path) -> str | None:
    """Guess canonical category from folder + filename."""
    fname = fpath.stem  # e.g. '纯棉短袖T恤-京东'
    keyword = fname.split("-")[0] if "-" in fname else fname
    for kw, cat in KEYWORD_CATEGORY.items():
        if kw in keyword:
            return cat
    return None


def normalize_sales(raw: str) -> int | None:
    if not raw or raw in ("未知", "无"):
        return None
    raw = raw.strip().replace("+", "").replace(",", "")
    if "万" in raw:
        try:
            return int(float(raw.replace("万", "")) * 10000)
        except ValueError:
            return None
    try:
        return int(float(raw))
    except ValueError:
        return None


def normalize_price(raw: str) -> float | None:
    if not raw or raw in ("未知", "无"):
        return None
    raw = raw.strip().replace("¥", "").replace(",", "")
    try:
        v = float(raw)
        return v if v > 0 else None
    except ValueError:
        return None


def normalize_rating(raw: str) -> float | None:
    if not raw or raw in ("未知", "无"):
        return None
    raw = raw.strip()
    if raw in ("五星", "好评"):
        return 4.8
    try:
        v = float(raw)
        return v if 0 < v <= 5 else None
    except ValueError:
        return None


def canonicalize_category(raw: str) -> str:
    return CATEGORY_ALIAS.get(raw) or CATEGORY_ALIAS.get(raw.lower()) or raw


def parse_line(line: str, fpath: Path) -> dict | None:
    line = line.strip()
    if not line:
        return None

    if "|" in line or "｜" in line:
        parts = re.split(r"\s*[|｜]\s*", line)
    else:
        parts = re.split(r"\s{2,}", line)

    if len(parts) < 7:
        return None

    name      = parts[0].strip()
    price_raw = parts[1].strip()
    plat_raw  = parts[2].strip()
    shop_raw  = parts[3].strip()
    rating_r  = parts[4].strip()
    sales_raw = parts[5].strip()
    cat_raw   = parts[6].strip()
    specs     = parts[7].strip() if len(parts) >= 8 else ""

    if name in ("商品名称", "名称") or price_raw in ("售价", "价格"):
        return None

    price = normalize_price(price_raw)
    if price is None:
        return None

    fname_plat = next(
        (p for p in ("京东", "淘宝", "天猫", "拼多多", "唯品会") if p in fpath.name), ""
    )
    platform  = PLATFORM_ALIAS.get(plat_raw, PLATFORM_ALIAS.get(fname_plat, plat_raw))
    shop_type = SHOP_TYPE_ALIAS.get(shop_raw, shop_raw)
    rating    = normalize_rating(rating_r)
    sales     = normalize_sales(sales_raw)

    category = canonicalize_category(cat_raw)

    # Fix swapped cat/specs: if cat_raw looks like specs, recover from path
    if looks_like_specs(cat_raw):
        specs    = cat_raw if not specs else specs
        inferred = infer_category_from_path(fpath)
        category = inferred if inferred else "未分类"
    else:
        category = canonicalize_category(cat_raw)
        # If category still unrecognised, try inferring from path
        if category not in CATEGORY_ALIAS.values():
            inferred = infer_category_from_path(fpath)
            if inferred:
                category = inferred

    specs_clean = specs if specs not in ("无", "未知", "") else ""

    return {
        "name":      name,
        "price":     price,
        "platform":  platform,
        "shop_type": shop_type,
        "rating":    rating,
        "sales":     sales,
        "category":  category,
        "specs":     specs_clean,
        "image_url": IMAGE_MAP.get(category, DEFAULT_IMAGE),
    }


def load_all() -> list[dict]:
    records = []
    for fpath in sorted(DATA_DIR.rglob("*.txt")):
        try:
            text = fpath.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            text = fpath.read_text(encoding="gbk", errors="replace")
        for line in text.splitlines():
            rec = parse_line(line, fpath)
            if rec:
                records.append(rec)
    return records


def assign_ids(records: list[dict]) -> list[dict]:
    counters: dict[str, int] = {}
    out = []
    for rec in records:
        pre = PREFIX_MAP.get(rec["category"], "prod")
        counters[pre] = counters.get(pre, 0) + 1
        out.append({
            "id":        f"{pre}_{counters[pre]:04d}",
            "name":      rec["name"],
            "category":  rec["category"],
            "specs":     rec["specs"],
            "price":     rec["price"],
            "platform":  rec["platform"],
            "shop_type": rec["shop_type"],
            "rating":    rec["rating"],
            "sales":     rec["sales"],
            "tags":      [],
            "image_url": rec["image_url"],
        })
    return out


if __name__ == "__main__":
    records  = load_all()
    products = assign_ids(records)

    out_path = DATA_DIR / "products.json"
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(products, f, ensure_ascii=False, indent=2)

    cats = Counter(p["category"] for p in products)
    print(f"Total: {len(products)} products | {len(cats)} categories")
    print()
    for cat, n in sorted(cats.items(), key=lambda x: -x[1]):
        print(f"  {n:5d}  {cat}")
    print(f"\nSaved to {out_path}")
