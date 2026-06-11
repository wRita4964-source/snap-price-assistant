import openai
import base64
import json
import os
from dotenv import load_dotenv

# 加载 .env 文件
load_dotenv()

API_KEY = os.getenv("VOLC_API_KEY")
EP = os.getenv("VOLC_EP")

client = openai.OpenAI(
    api_key=API_KEY,
    base_url="https://ark.cn-beijing.volces.com/api/v3"
)

# 读取一张本地商品图片（随便找一张鞋/手机/衣服的图）
with open("test_product.jpg", "rb") as f:
    image_data = base64.b64encode(f.read()).decode()

SYSTEM_PROMPT = """你是一个商品识别专家。用户会发给你一张商品图片，你需要识别商品信息并输出结构化JSON。

输出要求：
1. 只输出JSON，不要有任何其他文字
2. 严格按照以下格式：

{
  "category": "商品主类目，如运动鞋/手机/T恤",
  "brand": "品牌名，识别不出填null",
  "color": "主要颜色",
  "attributes": {
    "style": "风格特征，如休闲/运动/商务",
    "material": "材质，识别不出填null"
  },
  "keywords": ["用于检索的关键词，3-5个"],
  "confidence": 0.95,
  "suggestion_cards": 根据商品类目动态生成3-4张建议卡片，每张包含id/label/action三个字段。
  - 所有类目都可以有"查看同款低价"
  - 数码/家电类：加入"查看历史价格走势"
  - 服装/鞋类：加入"筛选尺码/颜色"  
  - 品牌商品：加入"只看官方旗舰店"
  - 卡片action字段从以下选取：sort_by_price / filter_official / similar_style / filter_size_color / price_history / compare_models
}"""

response = client.chat.completions.create(
    model="ep-20260514111211-cd94c",
    messages=[
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "user", "content": [
            {
                "type": "image_url",
                "image_url": {"url": f"data:image/jpeg;base64,{image_data}"}
            },
            {"type": "text", "text": "请识别这个商品"}
        ]}
    ],
    max_tokens=1000
)

raw = response.choices[0].message.content
print("原始输出：", raw)

# 验证是否是合法JSON
try:
    result = json.loads(raw)
    print("\n✅ JSON解析成功")
    print(json.dumps(result, ensure_ascii=False, indent=2))
except json.JSONDecodeError as e:
    print(f"\n❌ JSON解析失败: {e}")
    print("需要调整Prompt")