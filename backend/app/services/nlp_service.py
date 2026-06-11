import json
import os
from typing import Any, Dict

import openai
from dotenv import load_dotenv


load_dotenv()


DEFAULT_FILTER: Dict[str, Any] = {
    "max_price": None,
    "min_price": None,
    "min_rating": None,
    "color": None,
    "brand": None,
    "shop_type": None,
    "category": None,
    "sort_by": None,
}


class NLPService:
    def __init__(self):
        self.api_key = os.getenv("DEEPSEEK_API_KEY") or os.getenv("VOLC_API_KEY") or os.getenv("ARK_API_KEY")

        if not self.api_key:
            raise ValueError("环境变量 DEEPSEEK_API_KEY 未设置")

        self.client = openai.OpenAI(
            api_key=self.api_key,
            base_url="https://api.deepseek.com",
        )
        self.model = "deepseek-chat"

        self.system_prompt = """你是电商筛选条件解析器。
你的唯一任务是把用户自然语言筛选条件解析为固定JSON。

硬性规则：
1) 只输出JSON，不输出任何其他文字
2) 字段必须完整且固定为：
{
  "max_price": 数字或null,
  "min_price": 数字或null,
  "min_rating": 数字或null,
  "color": "字符串或null",
  "brand": "字符串或null",
  "shop_type": "官方旗舰店/专营店/普通店铺/null",
  "category": "字符串或null",
  "sort_by": "price_asc/sales/rating/recommended/null"
}
3) 映射规则（含示例）：
价格上限：
- "500以内"、"不超过500"、"500块以下"、"五百以内" → max_price: 500
价格下限：
- "100元以上"、"100块以上"、"超过100"、"一百以上"、"至少100" → min_price: 100
价格区间：
- "100到500"、"100~500元"、"一百到五百"、"100至500元之间" → min_price: 100, max_price: 500
渠道：
- "正品"、"官方"、"旗舰店"、"官方旗舰店"、"自营" → shop_type: "官方旗舰店"
排序-价格：
- "便宜的"、"实惠的"、"价格低的"、"最便宜" → sort_by: "price_asc"
排序-评分：
- "好评多的"、"评分高的"、"口碑好的"、"高分" → sort_by: "rating", min_rating: 4.7
排序-销量：
- "销量好的"、"热销的"、"买的人多的"、"畅销" → sort_by: "sales"
4) 用户没有提及的字段一律填 null，不要猜测，不要补全
5) 数值字段必须是数字类型，不要输出字符串数字
"""

    def parse_natural_language_filter(self, text: str) -> Dict[str, Any]:
        """调用 DeepSeek 解析自然语言筛选条件。

        失败策略：
        - JSON 解析失败时自动重试一次
        - 两次都失败返回默认空过滤对象（所有字段为null）
        """
        if not text or not text.strip():
            return DEFAULT_FILTER.copy()

        for _ in range(2):
            try:
                response = self.client.chat.completions.create(
                    model=self.model,
                    messages=[
                        {"role": "system", "content": self.system_prompt},
                        {"role": "user", "content": text},
                    ],
                    max_tokens=300,
                )

                raw_content = response.choices[0].message.content or ""
                result = self._parse_and_normalize_json(raw_content)
                return result
            except (json.JSONDecodeError, ValueError, TypeError):
                continue
            except Exception:
                continue

        return DEFAULT_FILTER.copy()

    def _parse_and_normalize_json(self, raw_content: str) -> Dict[str, Any]:
        cleaned = raw_content.strip()
        if cleaned.startswith("```"):
            cleaned = cleaned.replace("```json", "").replace("```", "").strip()

        parsed = json.loads(cleaned)
        if not isinstance(parsed, dict):
            raise ValueError("AI返回的筛选结果不是JSON对象")

        normalized = DEFAULT_FILTER.copy()
        for key in normalized.keys():
            normalized[key] = parsed.get(key, None)

        if normalized["shop_type"] in {"旗舰店", "官方", "自营"}:
            normalized["shop_type"] = "官方旗舰店"

        if normalized["sort_by"] not in {None, "price_asc", "sales", "rating", "recommended"}:
            normalized["sort_by"] = None

        if normalized["shop_type"] not in {None, "官方旗舰店", "专营店", "普通店铺"}:
            normalized["shop_type"] = None

        for num_key in ["max_price", "min_price", "min_rating"]:
            value = normalized[num_key]
            if value is None:
                continue
            if isinstance(value, (int, float)):
                continue
            raise ValueError(f"{num_key} 不是数字")

        for str_key in ["color", "brand", "category"]:
            value = normalized[str_key]
            if value is None:
                continue
            if not isinstance(value, str):
                raise ValueError(f"{str_key} 不是字符串")

        return normalized


nlp_service = NLPService()
