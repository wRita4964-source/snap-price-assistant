import openai
import base64
import json
import os
from typing import Dict, Any
from dotenv import load_dotenv

load_dotenv()


class AIService:
    def __init__(self):
        volc_key = os.getenv("VOLC_API_KEY")
        volc_ep = os.getenv("VOLC_EP")
        deepseek_key = os.getenv("DEEPSEEK_API_KEY")

        if volc_key and volc_ep:
            self.client = openai.OpenAI(
                api_key=volc_key,
                base_url="https://ark.cn-beijing.volces.com/api/v3",
            )
            self.model = volc_ep
        elif deepseek_key:
            self.client = openai.OpenAI(
                api_key=deepseek_key,
                base_url="https://api.deepseek.com",
            )
            self.model = "deepseek-chat"
        else:
            raise ValueError("请在 .env 中设置 VOLC_API_KEY+VOLC_EP 或 DEEPSEEK_API_KEY")

        self.system_prompt = """你是一个购物助手。用户会发给你一张商品图片，你需要识别商品并判断场景。

输出要求：
1. 只输出JSON，不要有任何其他文字
2. 严格按照以下格式：

{
  "category": "商品主类目，如真无线蓝牙耳机/智能手机/运动鞋",
  "brand": "品牌名，识别不出填null",
  "model": "具体型号，如iPhone 15 Pro/AirPods Pro 2/小米14 Pro，识别不出填null",
  "has_specific_model": true,
  "color": "主要颜色",
  "attributes": {
    "style": "风格特征",
    "material": "材质，识别不出填null"
  },
  "keywords": ["用于检索的关键词，3-5个"],
  "confidence": 0.95,
  "action_cards": [
    {"id": "c1", "emoji": "💰", "label": "同类商品比价", "action": "sort_by_price", "keywords_append": []},
    {"id": "c2", "emoji": "🛡️", "label": "只看官方旗舰店", "action": "filter_official", "keywords_append": []},
    {"id": "c3", "emoji": "🔍", "label": "相似商品推荐", "action": "similar_style", "keywords_append": []},
    {"id": "c4", "emoji": "📈", "label": "历史价格走势", "action": "price_history", "keywords_append": []}
  ]
}

品牌名输出规则（重要）：
- 必须输出中文品牌名，不要输出英文
- 常见品牌对照：THERMOS/膳魔师→膳魔师, Apple/苹果→苹果, Nike/耐克→耐克, Adidas/阿迪达斯→阿迪达斯, Samsung/三星→三星, Huawei/华为→华为, Xiaomi/小米→小米, Lenovo/联想→联想, Dell/戴尔→戴尔, HP/惠普→惠普, Sony/索尼→索尼, Canon/佳能→佳能, Nikon/尼康→尼康, Dyson/戴森→戴森, Panasonic/松下→松下, Philips/飞利浦→飞利浦, Midea/美的→美的, Gree/格力→格力, Haier/海尔→海尔

has_specific_model 判断规则：
- true: 可识别明确品牌+型号，如 iPhone 15 Pro / AirPods Pro 2 / Redmi Turbo 4 Pro / 戴森吹风机
  → 用户需求是"同款比价"，直接跳转跨平台比价页
- false: 泛品类商品，无明确品牌型号，如"一双运动鞋"/"保温杯"/"白色T恤"
  → 用户需求是"这个类别里有什么值得买"，展示行动卡片

action_cards 说明（固定4张，引导用户下一步行动，不是让用户做价值观选择）：
- 卡片1：💰 同类商品比价 → 直接进入商品列表按价格升序排列
- 卡片2：🛡️ 只看官方旗舰店 → 过滤非官方旗舰店，直接进商品列表
- 卡片3：🔍 相似商品推荐 → 同类目商品池，用户可自行排序
- 卡片4：📈 历史价格走势 → 展示该品类价格趋势，辅助购买时机判断

这4张卡片回答的是"下一步怎么买"，而不是"你更看重什么"。
keywords_append 全部保持空数组，行动语义本身已经足够明确。"""

    def recognize_product(self, image_bytes: bytes) -> Dict[str, Any]:
        image_base64 = base64.b64encode(image_bytes).decode('utf-8')

        try:
            response = self.client.chat.completions.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": self.system_prompt},
                    {"role": "user", "content": [
                        {
                            "type": "image_url",
                            "image_url": {"url": f"data:image/jpeg;base64,{image_base64}"}
                        },
                        {"type": "text", "text": "请识别这个商品"}
                    ]}
                ],
                max_tokens=1000
            )

            raw_content = response.choices[0].message.content

            try:
                return json.loads(raw_content)
            except json.JSONDecodeError as e:
                raise ValueError(f"AI返回的内容不是合法的JSON: {e}\n原始内容: {raw_content}")

        except Exception as e:
            raise Exception(f"AI识别调用失败: {str(e)}")


ai_service = AIService()
