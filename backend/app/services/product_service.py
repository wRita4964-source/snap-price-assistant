import json
import math
import os
import re
from typing import List, Dict, Any, Optional, Tuple, Set


ScoredProduct = Tuple[Dict[str, Any], int, int]


class ProductService:
    BRAND_CANONICAL = {
        "nike": "Nike",
        "耐克": "Nike",
        "adidas": "Adidas",
        "阿迪": "Adidas",
        "apple": "Apple",
        "苹果": "Apple",
        "华为": "华为",
        "huawei": "华为",
        "小米": "小米",
        "xiaomi": "小米",
        "oppo": "OPPO",
        "vivo": "vivo",
        "三星": "三星",
        "sony": "Sony",
        "bose": "Bose",
        "new balance": "New Balance",
        "nb": "New Balance",
        "puma": "Puma"
    }

    CATEGORY_HINTS = {
        "运动鞋": ["鞋", "跑", "运动鞋", "跑鞋", "跑步鞋", "球鞋", "air max", "ultraboost"],
        "手机": ["手机", "iphone", "安卓", "5g", "mate", "小米"],
        "蓝牙耳机": ["耳机", "降噪", "airpods", "freebuds", "wh-1000xm5", "wf-1000xm5"],
        "真无线蓝牙耳机": ["耳机", "降噪", "airpods", "freebuds", "wh-1000xm5", "wf-1000xm5"],
        "耳机": ["耳机", "降噪", "airpods", "freebuds", "wh-1000xm5", "wf-1000xm5"],
        "T恤/卫衣": ["t恤", "卫衣", "短袖", "长袖", "帽衫"],
        "保温杯": ["保温杯", "水杯", "杯", "420ml", "500ml"],
    }

    PLACEHOLDER_STRINGS = {"", "string", "null", "none", "undefined"}

    def __init__(self):
        self.products = []
        self.curated_products = []
        self.price_compare_products = []
        self._load_products()

    def _load_products(self):
        """加载原始商品库、curated 商品库、比价专用商品库"""
        data_dir = os.path.join(os.path.dirname(__file__), '..', '..', 'data')
        json_path = os.path.join(data_dir, 'products.json')
        curated_path = os.path.join(data_dir, 'curated_products.json')
        price_compare_path = os.path.join(data_dir, 'price_compare_products.json')
        try:
            with open(json_path, 'r', encoding='utf-8') as f:
                raw_products = json.load(f)
                self.products = [self._standardize_product(product) for product in raw_products]

            if os.path.exists(curated_path):
                with open(curated_path, 'r', encoding='utf-8') as f:
                    raw_curated_products = json.load(f)
                    self.curated_products = [self._standardize_product(product) for product in raw_curated_products]
            else:
                self.curated_products = []

            if os.path.exists(price_compare_path):
                with open(price_compare_path, 'r', encoding='utf-8') as f:
                    raw_price_compare_products = json.load(f)
                    self.price_compare_products = [self._standardize_product(product) for product in raw_price_compare_products]
            else:
                self.price_compare_products = []
        except FileNotFoundError:
            raise FileNotFoundError(f"商品数据文件不存在: {json_path}")
        except json.JSONDecodeError as e:
            raise ValueError(f"商品数据文件格式错误: {e}")

    def _suggestion_match_score(self, product: Dict[str, Any], query: str, category: str = "") -> int:
        score = 0
        name = str(product.get("name", ""))
        name_lower = name.lower()
        brand = str(product.get("brand", ""))
        normalized_brand = str(product.get("normalized_brand", ""))
        model = str(product.get("model", ""))
        model_key = str(product.get("model_key", ""))
        query_lower = query.lower().strip()
        normalized_query = self._normalize_model_text(query).lower()

        if category:
            if product.get("category") == category:
                score += 30
            elif any(hint.lower() in name_lower for hint in self.CATEGORY_HINTS.get(category, [])):
                score += 10
            else:
                return -1

        if product.get("is_curated"):
            score += 200

        if query_lower == normalized_brand:
            score += 80
        elif query_lower and query_lower in normalized_brand:
            score += 50

        if normalized_query and normalized_query == model_key.lower():
            score += 120
        elif normalized_query and normalized_query in model_key.lower():
            score += 90

        if query_lower and query_lower == model.lower():
            score += 100
        elif query_lower and query_lower in model.lower():
            score += 70

        if query_lower and query_lower in name_lower:
            score += 40

        if brand and query_lower and query_lower in brand.lower():
            score += 40

        return score

    def _price_compare_pool(self) -> List[Dict[str, Any]]:
        if self.price_compare_products:
            return self.price_compare_products
        if self.curated_products:
            return self.curated_products
        return self.products

    def _normalized_compare_category(self, category: str) -> str:
        lowered = (category or "").strip().lower()
        if any(token in lowered for token in ["耳机", "airpods", "freebuds", "sony", "bose"]):
            return "耳机"
        if any(token in lowered for token in ["手机", "iphone", "mate", "pura", "小米", "redmi"]):
            return "手机"
        if any(token in lowered for token in ["杯", "保温"]):
            return "保温杯"
        if any(token in lowered for token in ["鞋", "air max", "ultraboost", "pegasus"]):
            return "运动鞋"
        return category.strip()

    def list_price_compare_models(self, category: str, query: str = "", limit: int = 30) -> List[Dict[str, str]]:
        normalized_category = self._normalized_compare_category(category)
        normalized_query = self._normalize_model_text(query).lower().strip()
        seen = set()
        models = []

        for product in self._price_compare_pool():
            if normalized_category and str(product.get("category", "")) != normalized_category:
                continue

            brand = str(product.get("brand", "")).strip()
            model = str(product.get("model", "")).strip()
            model_key = str(product.get("model_key", "")).strip()
            if not model or not model_key:
                continue

            search_text = f"{brand} {model} {model_key}".lower()
            if normalized_query and normalized_query not in search_text:
                continue

            dedupe_key = (normalized_category, model_key)
            if dedupe_key in seen:
                continue
            seen.add(dedupe_key)
            models.append({
                "category": normalized_category,
                "brand": brand,
                "model": model,
                "model_key": model_key,
                "label": f"{brand} {model}".strip(),
            })

        models.sort(key=lambda item: (item["brand"], item["model"]))
        return models[:limit]

    def get_model_suggestions(self, query: str, category: str = "", limit: int = 10) -> List[str]:
        models = self.list_price_compare_models(category=category, query=query, limit=limit)
        return [item["label"] for item in models]

    def _find_best_match_product(self, category: str, brand: str = "", model: str = "") -> Optional[Dict[str, Any]]:
        normalized_category = self._normalized_compare_category(category)
        normalized_model = self._normalize_model_text(model).lower().strip()
        if not normalized_model:
            return None

        for product in self._price_compare_pool():
            if normalized_category and str(product.get("category", "")) != normalized_category:
                continue
            product_model = self._normalize_model_text(str(product.get("model", ""))).lower()
            product_label = f"{product.get('brand', '')} {product.get('model', '')}".strip().lower()
            product_key = str(product.get("model_key", "")).lower()
            if normalized_model in {product_model, product_label, product_key}:
                return product
            if normalized_model and normalized_model in product_label:
                return product
        return None

    def compare_products(self, category: str, brand: str = "", model: str = "") -> Dict[str, Any]:
        base_product = self._find_best_match_product(category=category, brand=brand, model=model)
        if not base_product:
            return {"total": 0, "items": [], "base_product": None, "model_key": ""}

        target_category = str(base_product.get("category", ""))
        target_model_key = str(base_product.get("model_key", ""))

        if not target_model_key:
            return {"total": 0, "items": [], "base_product": self._annotate_price_risk(base_product), "model_key": ""}

        items = []
        compare_pool = self._price_compare_pool()
        for product in compare_pool:
            if str(product.get("category", "")) != target_category:
                continue
            if str(product.get("model_key", "")) != target_model_key:
                continue

            annotated = self._annotate_price_risk(product)
            annotated["recommendation_reason"] = self._generate_recommendation_reason(annotated, {}, "price_asc")
            items.append(annotated)

        items.sort(key=lambda item: (self._safe_float(item.get("price"), float("inf")), -self._safe_float(item.get("rating")), -self._safe_int(item.get("sales"))))

        return {
            "total": len(items),
            "items": items,
            "base_product": self._annotate_price_risk(base_product),
            "model_key": target_model_key,
        }

    def search_products(
        self,
        keywords: List[str],
        filters: Optional[Dict[str, Any]] = None,
        sort_by: str = "recommended"
    ) -> Dict[str, Any]:
        """
        双层搜索：
        1) Precision Search Layer: 严格满足用户显式条件
        2) Discovery Recommendation Layer: 在精准结果之外给探索推荐
        """
        normalized_filters = self._normalize_filters(filters or {})
        processed_keywords = self._preprocess_keywords(keywords)

        scored_products = self._score_by_keywords(processed_keywords, strict_threshold=True)
        filtered_scored_products = self._apply_filters(scored_products, normalized_filters)

        if not filtered_scored_products:
            fallback_keywords = self._build_fallback_keywords(processed_keywords)
            if fallback_keywords:
                fallback_scored_products = self._score_by_keywords(fallback_keywords, strict_threshold=False)
                filtered_scored_products = self._apply_filters(fallback_scored_products, normalized_filters)

        sorted_products = self._sort_products(filtered_scored_products, sort_by)

        items = [self._annotate_price_risk(product) for product, _, _ in sorted_products]
        
        for item in items:
            item['recommendation_reason'] = self._generate_recommendation_reason(item, normalized_filters, sort_by)
        
        discovery_items = self._build_discovery_items(items, processed_keywords, normalized_filters)
        suggestion_cards = self._build_suggestion_cards(items, discovery_items, normalized_filters)

        return {
            "total": len(items),
            "items": items,
            "discovery_items": discovery_items,
            "suggestion_cards": suggestion_cards,
        }

    @staticmethod
    def _safe_float(value, default: float = 0.0) -> float:
        try:
            return float(value) if value is not None else default
        except (TypeError, ValueError):
            return default

    @staticmethod
    def _safe_int(value, default: int = 0) -> int:
        try:
            return int(value) if value is not None else default
        except (TypeError, ValueError):
            return default

    def _extract_brand(self, product: Dict[str, Any]) -> str:
        existing_brand = str(product.get("brand", "")).strip()
        if existing_brand:
            return existing_brand

        name = str(product.get("name", ""))
        lowered_name = name.lower()
        for alias, canonical in self.BRAND_CANONICAL.items():
            if alias in lowered_name:
                return canonical
        return existing_brand

    @staticmethod
    def _normalize_model_text(text: str) -> str:
        normalized = text.upper()
        replacements = {
            "（": " ",
            "）": " ",
            "(": " ",
            ")": " ",
            "【": " ",
            "】": " ",
            "[": " ",
            "]": " ",
            "-": " ",
            "_": " ",
            "/": " ",
            "USB C": "USB-C",
            "TYPE C": "USB-C",
            "第 二 代": "2代",
            "第二代": "2代",
            "二代": "2代",
        }
        for old, new in replacements.items():
            normalized = normalized.replace(old, new)
        normalized = re.sub(r"\s+", " ", normalized).strip()
        return normalized

    def _extract_model_key(self, product: Dict[str, Any], brand: str) -> str:
        name = str(product.get("name", "")).strip()
        if not name:
            return ""

        normalized = self._normalize_model_text(name)
        if brand:
            normalized = normalized.replace(brand.upper(), " ")
        normalized = re.sub(r"\b(官方旗舰店|旗舰店|专营店|自营|适用|通用|无线|蓝牙|耳机|保温杯|手机|运动鞋|跑鞋)\b", " ", normalized)
        normalized = re.sub(r"\b(黑色|白色|银色|灰色|蓝色|粉色|紫色|420ML|400ML|500ML|600ML|316L)\b", " ", normalized)
        normalized = re.sub(r"\s+", " ", normalized).strip()

        patterns = [
            r"AIRPODS\s+PRO\s*(?:2|2代)?",
            r"FREEBUDS\s*(?:SE\s*2|SE|PRO\s*2|PRO|\d+)",
            r"WH\s*1000XM\d+",
            r"REDMI\s*TURBO\s*\d+\s*PRO",
            r"IPHONE\s*\d+\s*(?:PRO\s*MAX|PRO|PLUS)?",
            r"316L\s*不锈钢保温杯\s*\d+ML",
            r"不锈钢保温杯\s*\d+ML",
        ]
        for pattern in patterns:
            match = re.search(pattern, normalized, flags=re.IGNORECASE)
            if match:
                return re.sub(r"\s+", " ", match.group(0)).strip().upper()

        tokens = [token for token in normalized.split() if token]
        return " ".join(tokens[:4]).upper()

    def _standardize_product(self, product: Dict[str, Any]) -> Dict[str, Any]:
        standardized = dict(product)
        brand = self._extract_brand(standardized)
        standardized["brand"] = brand
        standardized["normalized_brand"] = brand.lower() if brand else ""

        existing_model = str(standardized.get("model", "")).strip()
        existing_model_key = str(standardized.get("model_key", "")).strip()
        is_curated = bool(standardized.get("is_curated"))
        has_explicit_compare_fields = bool(existing_model and existing_model_key)
        is_valid_model = bool(standardized.get("is_valid_model")) or is_curated or has_explicit_compare_fields

        if is_valid_model and existing_model:
            standardized["model"] = existing_model
            standardized["model_key"] = existing_model_key or self._normalize_model_text(existing_model).lower()
        else:
            standardized["model"] = ""
            standardized["model_key"] = ""
            standardized["is_valid_model"] = False
        return standardized

    @staticmethod
    def _median(values: List[float]) -> float:
        sorted_values = sorted(v for v in values if v > 0)
        if not sorted_values:
            return 0.0
        mid = len(sorted_values) // 2
        if len(sorted_values) % 2 == 0:
            return (sorted_values[mid - 1] + sorted_values[mid]) / 2
        return sorted_values[mid]

    @staticmethod
    def _percentile(sorted_values: List[float], percentile: float) -> float:
        if not sorted_values:
            return 0.0
        if len(sorted_values) == 1:
            return sorted_values[0]
        position = (len(sorted_values) - 1) * percentile
        lower = math.floor(position)
        upper = math.ceil(position)
        if lower == upper:
            return sorted_values[lower]
        weight = position - lower
        return sorted_values[lower] * (1 - weight) + sorted_values[upper] * weight

    def _category_median_price(self, category: str) -> float:
        category_prices = [
            self._safe_float(product.get("price"))
            for product in self.products
            if product.get("category") == category and self._safe_float(product.get("price")) > 0
        ]
        return self._median(category_prices)

    def _get_price_risk_level(self, product: Dict[str, Any]) -> str:
        category = str(product.get("category", ""))
        price = self._safe_float(product.get("price"))
        median_price = self._category_median_price(category)

        if price <= 0 or median_price <= 0:
            return "normal"
        if price < median_price * 0.15:
            return "high"
        if price < median_price * 0.30:
            return "medium"
        return "normal"

    def _annotate_price_risk(self, product: Dict[str, Any]) -> Dict[str, Any]:
        annotated = dict(product)
        risk_level = self._get_price_risk_level(product)
        annotated["risk_level"] = risk_level
        annotated["is_suspicious_low_price"] = risk_level in {"high", "medium"}
        return annotated

    def _price_risk_penalty(self, product: Dict[str, Any]) -> float:
        risk_level = product.get("risk_level") or self._get_price_risk_level(product)
        if risk_level == "high":
            return 100.0
        if risk_level == "medium":
            return 20.0
        return 0.0

    def _generate_recommendation_reason(
        self,
        product: Dict[str, Any],
        filters: Dict[str, Any],
        sort_by: str
    ) -> str:
        reasons = []

        if sort_by == 'price_asc':
            reasons.append("同类低价优先")

        rating = self._safe_float(product.get('rating'))
        if rating >= 4.8:
            reasons.append("高评分口碑好")
        elif rating >= 4.5:
            reasons.append("评分优秀")

        shop_type = product.get('shop_type', '')
        if shop_type == '官方旗舰店':
            reasons.append("官方正品保障")

        sales = self._safe_int(product.get('sales'))
        if sales >= 10000:
            reasons.append("销量过万")
        elif sales >= 5000:
            reasons.append("热销商品")

        risk_level = product.get('risk_level') or self._get_price_risk_level(product)
        if risk_level == 'high':
            reasons.append("价格远低于市场常见水平")
        elif risk_level == 'medium':
            reasons.append("价格明显偏低，建议核实规格")

        if filters.get('max_price'):
            if self._safe_float(product.get('price')) <= filters['max_price'] * 0.7:
                reasons.append("价格实惠")

        return " · ".join(reasons) if reasons else "综合推荐"

    def _normalize_filters(self, filters: Dict[str, Any]) -> Dict[str, Any]:
        nested_filters = filters.get("filters") if isinstance(filters.get("filters"), dict) else {}

        merged = {
            "min_price": filters.get("min_price", nested_filters.get("min_price")),
            "max_price": filters.get("max_price", nested_filters.get("max_price")),
            "min_rating": filters.get("min_rating", nested_filters.get("min_rating")),
            "shop_type": filters.get("shop_type", nested_filters.get("shop_type")),
            "color": filters.get("color", nested_filters.get("color")),
            "brand": filters.get("brand", nested_filters.get("brand")),
        }

        for key in ["shop_type", "color", "brand"]:
            value = merged.get(key)
            if isinstance(value, str) and value.strip().lower() in {"", "string", "null", "none", "undefined"}:
                merged[key] = None

        for key in ["min_price", "max_price", "min_rating"]:
            value = merged.get(key)
            if value in [None, ""]:
                merged[key] = None
                continue
            try:
                numeric = float(value)
                merged[key] = None if numeric <= 0 else numeric
            except (TypeError, ValueError):
                merged[key] = None

        return merged

    def _preprocess_keywords(self, keywords: List[str]) -> List[str]:
        brand_canonical = {
            "nike": "Nike", "耐克": "Nike",
            "adidas": "Adidas", "阿迪": "Adidas",
            "apple": "Apple", "苹果": "Apple",
            "huawei": "华为", "华为": "华为",
            "xiaomi": "小米", "小米": "小米",
            "oppo": "OPPO", "vivo": "vivo",
            "三星": "三星", "sony": "Sony", "bose": "Bose",
            "new balance": "New Balance", "nb": "New Balance", "puma": "Puma"
        }
        category_hints = {
            "运动鞋": ["鞋", "跑", "运动鞋", "跑鞋", "跑步鞋", "球鞋"],
            "手机": ["手机", "iphone", "安卓", "5g"],
            "T恤/卫衣": ["t恤", "卫衣", "短袖", "长袖", "帽衫"],
            "保温杯": ["保温杯", "水杯", "杯"],
            "耳机": ["耳机", "降噪", "airpods"]
        }

        normalized = [k.strip() for k in keywords if isinstance(k, str) and k.strip()]
        expanded: List[str] = []

        for kw in normalized:
            low = kw.lower()
            expanded.append(kw)
            expanded.append(self._normalize_model_text(kw))

            for alias, brand in brand_canonical.items():
                if alias in low:
                    expanded.append(brand)

            for category, hints in category_hints.items():
                if any(h in low for h in hints):
                    expanded.append(category)

        deduped: List[str] = []
        seen = set()
        for x in expanded:
            k = x.lower()
            if k not in seen:
                seen.add(k)
                deduped.append(x)

        return deduped

    def _build_fallback_keywords(self, keywords: List[str]) -> List[str]:
        brand_canonical = {
            "nike": "Nike", "耐克": "Nike",
            "adidas": "Adidas", "阿迪": "Adidas",
            "apple": "Apple", "苹果": "Apple",
            "huawei": "华为", "华为": "华为",
            "xiaomi": "小米", "小米": "小米",
            "oppo": "OPPO", "vivo": "vivo",
            "三星": "三星", "sony": "Sony", "bose": "Bose",
            "new balance": "New Balance", "nb": "New Balance", "puma": "Puma"
        }
        category_hints = {
            "运动鞋": ["鞋", "跑", "运动鞋", "跑鞋", "跑步鞋", "球鞋"],
            "手机": ["手机", "iphone", "安卓", "5g"],
            "T恤/卫衣": ["t恤", "卫衣", "短袖", "长袖", "帽衫"],
            "保温杯": ["保温杯", "水杯", "杯"],
            "耳机": ["耳机", "降噪", "airpods"]
        }

        fallback: List[str] = []
        for kw in keywords:
            low = kw.lower()
            for alias, brand in brand_canonical.items():
                if alias in low:
                    fallback.append(brand)
            for category, hints in category_hints.items():
                if category.lower() in low or any(h in low for h in hints):
                    fallback.append(category)

        deduped: List[str] = []
        seen = set()
        for x in fallback:
            k = x.lower()
            if k not in seen:
                seen.add(k)
                deduped.append(x)

        return deduped

    def _score_by_keywords(self, keywords: List[str], strict_threshold: bool = True) -> List[ScoredProduct]:
        """精准检索层召回：关键词加权+命中门槛，不主动放宽条件。"""
        if not keywords:
            return [(product, 1, 0) for product in self.products]

        normalized_keywords = [k.strip().lower() for k in keywords if isinstance(k, str) and k.strip()]
        if not normalized_keywords:
            return [(product, 1, 0) for product in self.products]

        required_matches = 1
        scored: List[ScoredProduct] = []

        for product in self.products:
            category = str(product.get("category", "")).lower()
            brand = str(product.get("brand", "")).lower()
            normalized_brand = str(product.get("normalized_brand", "")).lower()
            model_key = str(product.get("model_key", "")).lower()
            name = str(product.get("name", "")).lower()
            tags = " ".join(product.get("tags", [])).lower()

            score = 0
            matched_keyword_count = 0

            for keyword in normalized_keywords:
                matched_this_keyword = False
                normalized_keyword = self._normalize_model_text(keyword).lower()

                if keyword in category:
                    score += 3
                    matched_this_keyword = True
                if keyword in brand or keyword in normalized_brand:
                    score += 3
                    matched_this_keyword = True
                if keyword in name:
                    score += 1
                    matched_this_keyword = True
                if keyword in tags:
                    score += 1
                    matched_this_keyword = True
                if normalized_keyword and normalized_keyword in model_key:
                    score += 6
                    matched_this_keyword = True

                if matched_this_keyword:
                    matched_keyword_count += 1

            if score > 0 and matched_keyword_count >= required_matches:
                scored.append((product, score, matched_keyword_count))

        scored.sort(key=lambda item: (item[1], item[2]), reverse=True)
        return scored

    def _apply_filters(
        self,
        scored_products: List[ScoredProduct],
        filters: Dict[str, Any]
    ) -> List[ScoredProduct]:
        """精准检索层过滤：严格执行用户显式条件。"""
        filtered = scored_products

        if filters.get("min_price") is not None:
            min_price = float(filters["min_price"])
            filtered = [(p, s, m) for p, s, m in filtered if self._safe_float(p.get("price")) >= min_price]

        if filters.get("max_price") is not None:
            max_price = float(filters["max_price"])
            filtered = [(p, s, m) for p, s, m in filtered if self._safe_float(p.get("price")) <= max_price]

        if filters.get("min_rating") is not None:
            min_rating = float(filters["min_rating"])
            filtered = [(p, s, m) for p, s, m in filtered if self._safe_float(p.get("rating")) >= min_rating]

        if filters.get("shop_type"):
            shop_type = str(filters["shop_type"])
            filtered = [(p, s, m) for p, s, m in filtered if p.get("shop_type") == shop_type]

        if filters.get("color"):
            color_filter = str(filters["color"]).lower()
            filtered = [(p, s, m) for p, s, m in filtered if color_filter in str(p.get("color", "")).lower()]

        if filters.get("brand"):
            brand = str(filters["brand"])
            canonical_brand = self.BRAND_CANONICAL.get(brand.lower(), brand)
            brand_lower = canonical_brand.lower()
            filtered = [
                (p, s, m) for p, s, m in filtered
                if str(p.get("brand", "")).lower() == brand_lower
                or str(p.get("normalized_brand", "")).lower() == brand_lower
                or brand_lower in str(p.get("name", "")).lower()
            ]

        return filtered

    def _sort_products(
        self,
        scored_products: List[ScoredProduct],
        sort_by: str
    ) -> List[ScoredProduct]:
        """精准结果排序：先召回相关商品，再按用户选择的排序方式真实排序。"""
        if not scored_products:
            return []

        products = [item[0] for item in scored_products]

        if sort_by == "price_asc":
            return sorted(
                scored_products,
                key=lambda item: (
                    self._safe_float(item[0].get("price"), float("inf")),
                    -self._safe_float(item[0].get("rating")),
                    -self._safe_int(item[0].get("sales")),
                ),
            )

        if sort_by == "sales":
            return sorted(
                scored_products,
                key=lambda item: (
                    -self._safe_int(item[0].get("sales")),
                    -self._safe_float(item[0].get("rating")),
                    self._safe_float(item[0].get("price"), float("inf")),
                ),
            )

        if sort_by == "rating":
            return sorted(
                scored_products,
                key=lambda item: (
                    -self._safe_float(item[0].get("rating")),
                    -self._safe_int(item[0].get("sales")),
                    self._safe_float(item[0].get("price"), float("inf")),
                ),
            )

        prices = [self._safe_float(product.get("price")) for product in products if self._safe_float(product.get("price")) > 0]
        min_price = min(prices) if prices else 0.0
        max_price = max(prices) if prices else 0.0
        price_span = max(max_price - min_price, 1.0)

        def recommended_score(product: Dict[str, Any]) -> float:
            rating_score = self._safe_float(product.get("rating")) / 5.0
            sales_score = min(self._safe_float(product.get("sales")) / 10000.0, 1.0)

            price = self._safe_float(product.get("price"))
            if price <= 0:
                price_score = 0.0
            else:
                price_score = 1.0 - ((price - min_price) / price_span)
                price_score = max(0.0, min(price_score, 1.0))

            shop_score = 1.0 if product.get("shop_type") == "官方旗舰店" else 0.6

            base_score = (
                rating_score * 0.35
                + sales_score * 0.30
                + price_score * 0.20
                + shop_score * 0.15
            )
            return base_score - self._price_risk_penalty(product)

        return sorted(
            scored_products,
            key=lambda item: (
                -recommended_score(item[0]),
                -self._safe_float(item[0].get("rating")),
                -self._safe_int(item[0].get("sales")),
                self._safe_float(item[0].get("price"), float("inf")),
            ),
        )

    def _build_discovery_items(
        self,
        precision_items: List[Dict[str, Any]],
        keywords: List[str],
        filters: Dict[str, Any],
        limit: int = 12,
    ) -> List[Dict[str, Any]]:
        """探索推荐层：在精准结果之外给用户发现空间。"""
        if not precision_items:
            return []

        base = precision_items[0]
        base_brand = str(base.get("brand", ""))
        base_category = str(base.get("category", ""))
        base_color = str(base.get("color", ""))
        base_price = float(base.get("price", 0))

        precision_ids: Set[str] = {str(item.get("id")) for item in precision_items}
        candidate_by_id: Dict[str, Dict[str, Any]] = {}

        def add_candidate(p: Dict[str, Any]):
            pid = str(p.get("id"))
            if not pid or pid in precision_ids:
                return
            candidate_by_id[pid] = p

        # 1) 同品牌其他颜色
        for p in self.products:
            if p.get("brand") == base_brand and p.get("category") == base_category and p.get("color") != base_color:
                add_candidate(p)

        # 2) 同品牌热门款（销量）
        same_brand = [p for p in self.products if p.get("brand") == base_brand and str(p.get("id")) not in precision_ids]
        same_brand.sort(key=lambda x: self._safe_float(x.get("sales")), reverse=True)
        for p in same_brand[:5]:
            add_candidate(p)

        # 3) 同类目同价位平替（不同品牌）
        min_price = max(0.0, base_price * 0.8)
        max_price = base_price * 1.2
        for p in self.products:
            if p.get("category") == base_category and p.get("brand") != base_brand:
                price = self._safe_float(p.get("price"))
                if min_price <= price <= max_price:
                    add_candidate(p)

        # 4) 同类目低价爆款
        for p in self.products:
            if p.get("category") == base_category and self._safe_float(p.get("price")) <= base_price and self._safe_float(p.get("sales")) >= 6000:
                add_candidate(p)

        discovery_items = list(candidate_by_id.values())
        discovery_items.sort(
            key=lambda p: (self._safe_float(p.get("rating")) * 0.5 + min(self._safe_float(p.get("sales")) / 10000, 1) * 0.5),
            reverse=True,
        )

        return discovery_items[:limit]

    def _build_suggestion_cards(
        self,
        precision_items: List[Dict[str, Any]],
        discovery_items: List[Dict[str, Any]],
        filters: Dict[str, Any],
    ) -> List[Dict[str, Any]]:
        """建议卡片（后续可切换为AI动态生成）。"""
        if not precision_items:
            return []

        base = precision_items[0]
        cards: List[Dict[str, Any]] = [
            {
                "type": "other_colors",
                "title": "试试其他配色",
                "description": "查看同款不同颜色，找到更适合你的风格",
                "mode": "other_colors",
                "params": {
                    "brand": base.get("brand"),
                    "category": base.get("category"),
                },
            },
            {
                "type": "budget_option",
                "title": "看看同价位平替",
                "description": "保留核心需求，探索更有性价比的选择",
                "mode": "budget_option",
                "params": {
                    "category": base.get("category"),
                    "target_price": base.get("price"),
                },
            },
            {
                "type": "hot_sale",
                "title": "近期销量最高",
                "description": "参考真实购买热度，快速缩小决策范围",
                "mode": "hot_sale",
                "params": {
                    "category": base.get("category"),
                },
            },
        ]

        if filters.get("max_price") is not None:
            cards.append(
                {
                    "type": "price_history",
                    "title": "查看价格敏感推荐",
                    "description": "在你的预算附近查找更高评分商品",
                    "mode": "price_sensitive",
                    "params": {
                        "max_price": filters.get("max_price"),
                        "category": base.get("category"),
                    },
                }
            )

        return cards

    def generate_price_bands(
        self,
        keywords: List[str],
        filters: Optional[Dict[str, Any]] = None,
    ) -> List[Dict[str, Any]]:
        """
        根据商品池自动生成价格区间，帮助用户进行预算决策。
        采用四分位数分段，避免极端价格拉坏区间分布。
        """
        normalized_filters = self._normalize_filters(filters or {})
        processed_keywords = self._preprocess_keywords(keywords)

        scored_products = self._score_by_keywords(processed_keywords, strict_threshold=True)
        filtered_scored_products = self._apply_filters(scored_products, normalized_filters)

        if not filtered_scored_products:
            return []

        products = [self._annotate_price_risk(product) for product, _, _ in filtered_scored_products]
        prices = sorted(
            self._safe_float(product.get('price'))
            for product in products
            if self._safe_float(product.get('price')) > 0
        )

        if not prices:
            return []

        q1 = self._percentile(prices, 0.25)
        q2 = self._percentile(prices, 0.50)
        q3 = self._percentile(prices, 0.75)

        boundaries = sorted({prices[0], q1, q2, q3, prices[-1]})
        if len(boundaries) < 2:
            return []

        band_labels = [
            ('入门款', '更适合预算敏感用户，建议重点核对规格与版本'),
            ('主流款', '价格与配置相对均衡，是多数用户的常见选择'),
            ('品质款', '配置和体验更完整，适合更重视品质的用户'),
            ('旗舰款', '价格更高，通常对应更完整配置或品牌溢价'),
        ]

        price_bands = []

        for index in range(len(boundaries) - 1):
            band_min = boundaries[index]
            band_max = boundaries[index + 1]
            is_last_band = index == len(boundaries) - 2
            label, default_description = band_labels[min(index, len(band_labels) - 1)]

            if is_last_band:
                band_products = [
                    product for product in products
                    if self._safe_float(product.get('price')) >= band_min
                ]
            else:
                band_products = [
                    product for product in products
                    if band_min <= self._safe_float(product.get('price')) < band_max
                ]

            if not band_products:
                continue

            count = len(band_products)
            avg_price = sum(self._safe_float(p.get('price')) for p in band_products) / count
            rated_products = [p for p in band_products if self._safe_float(p.get('rating')) > 0]
            avg_rating = (
                sum(self._safe_float(p.get('rating')) for p in rated_products) / len(rated_products)
                if rated_products else None
            )

            high_risk_count = sum(1 for p in band_products if p.get('risk_level') == 'high')
            medium_risk_count = sum(1 for p in band_products if p.get('risk_level') == 'medium')
            suspicious_ratio = (high_risk_count + medium_risk_count) / count
            is_warning = high_risk_count > 0 or suspicious_ratio >= 0.35

            if high_risk_count > 0:
                description = '该区间存在明显偏低价格商品，可能是引流价、配件价或特殊活动，建议重点核对规格'
            elif medium_risk_count > 0:
                description = '该区间包含部分明显低价商品，购买前建议确认版本、数量和适用条件'
            else:
                description = default_description

            display_range = (
                f'{int(round(band_min))}元以上'
                if is_last_band else
                f'{int(round(band_min))}~{int(round(band_max))}元'
            )

            price_bands.append({
                'min_price': round(band_min, 2),
                'max_price': None if is_last_band else round(band_max, 2),
                'label': label,
                'description': description,
                'is_warning': is_warning,
                'count': count,
                'avg_price': round(avg_price, 2),
                'avg_rating': round(avg_rating, 2) if avg_rating is not None else None,
                'display_range': display_range,
                'high_risk_count': high_risk_count,
                'medium_risk_count': medium_risk_count,
            })

        return price_bands

    def get_discovery_by_mode(
        self,
        mode: str,
        base_product: Dict[str, Any],
        limit: int = 12,
    ) -> List[Dict[str, Any]]:
        """根据建议卡片模式返回探索推荐。"""
        base_id = str(base_product.get("id", ""))
        base_brand = str(base_product.get("brand", ""))
        base_category = str(base_product.get("category", ""))
        base_color = str(base_product.get("color", ""))
        base_price = float(base_product.get("price", 0))

        candidates: List[Dict[str, Any]] = []

        if mode == "other_colors":
            candidates = [
                p for p in self.products
                if p.get("brand") == base_brand
                and p.get("category") == base_category
                and p.get("color") != base_color
                and str(p.get("id")) != base_id
            ]
        elif mode == "budget_option":
            candidates = [
                p for p in self.products
                if p.get("category") == base_category
                and p.get("brand") != base_brand
                and self._safe_float(p.get("price")) <= base_price
                and str(p.get("id")) != base_id
            ]
        elif mode == "hot_sale":
            candidates = [
                p for p in self.products
                if p.get("category") == base_category and str(p.get("id")) != base_id
            ]
            candidates.sort(key=lambda x: self._safe_float(x.get("sales")), reverse=True)
        elif mode == "price_sensitive":
            candidates = [
                p for p in self.products
                if p.get("category") == base_category and str(p.get("id")) != base_id
            ]
            candidates.sort(key=lambda x: self._safe_float(x.get("price")))
        else:
            candidates = [
                p for p in self.products
                if p.get("category") == base_category and str(p.get("id")) != base_id
            ]

        if mode != "hot_sale":
            candidates.sort(
                key=lambda x: (self._safe_float(x.get("rating")), self._safe_float(x.get("sales"))),
                reverse=True,
            )

        return candidates[:limit]


product_service = ProductService()
