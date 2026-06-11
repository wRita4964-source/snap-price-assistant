# AI 拍照识物与智能比价购物助手

> Snap Price Shopping Assistant — 拍一张照片，AI 帮你找到全网最低价

---

## 项目简介

用户拍下任意商品，AI 自动识别品类和品牌，根据识别置信度智能分流：

- **识别出具体型号** → 直接进入跨平台比价页，展示京东 / 天猫 / 拼多多 / 唯品会价格对比
- **识别出品类但无具体型号** → 展示四张决策卡片（同类商品比价 / 只看官方渠道 / 相似商品推荐 / 历史价格走势），用户进入商品列表后可用自然语言追加筛选（"300元以内旗舰店"、"评分高的"）

---

## 核心功能

| 功能 | 说明 |
|------|------|
| AI 拍照识物 | 调用视觉大模型，输出品类 / 品牌 / 型号 / 颜色 / 风格，结构化 JSON |
| 场景智能分流 | `has_specific_model` 标志位控制，明确型号直接比价，泛品类展示决策卡片 |
| 跨平台比价 | 4 平台价格对比，最低价高亮，平台角标区分 |
| 属性标签就地编辑 | 点击品牌 / 颜色 / 风格标签原地展开 TextField，回车或失焦提交，无弹窗 |
| 自然语言筛选 | LLM 解析"120~150元旗舰店"为结构化过滤条件，支持价格区间 / 渠道 / 排序 |
| 历史价格走势 | 前端本地生成 180 天模拟价格曲线，标注历史高低点，AI 结论判断购买时机 |
| 型号手动补全 | 识别不出型号时，药丸入口支持输入关键词 → 实时补全 → 直接跳转比价 |
| 商品详情 + AI 分析 | 三段式分析：适合人群 / 商品优势 / 注意事项 |

---

## 技术栈

| 层级 | 技术 |
|------|------|
| 客户端 | Flutter 3.x（Android / iOS） |
| 后端 | Python 3.11 + FastAPI |
| AI 识别 | 火山引擎豆包视觉模型（兼容 OpenAI SDK） |
| 自然语言筛选 | 火山引擎豆包（同一 API，独立 Prompt） |
| 数据 | Mock JSON 数据集（3000+ 条商品，6 大类目，4 平台） |
| 图表 | fl_chart（历史价格走势折线图） |

---

## 项目结构

```
snap-price-shopping-assistant/
├── backend/                        # Python + FastAPI 后端
│   ├── app/
│   │   ├── api/
│   │   │   ├── recognize.py        # POST /api/recognize  — AI 识别
│   │   │   ├── search.py           # POST /api/search     — 商品搜索
│   │   │   ├── filter.py           # POST /api/filter/nl  — 自然语言筛选
│   │   │   └── suggest.py          # GET  /api/suggest    — 型号补全
│   │   └── services/
│   │       ├── ai_service.py       # VLM 识别 + 场景判断 Prompt
│   │       ├── product_service.py  # 搜索 / 排序 / 价格区间 / 风险标记
│   │       └── nlp_service.py      # 自然语言 → 结构化过滤条件
│   ├── data/
│   │   └── products.json           # Mock 商品数据集
│   ├── main.py                     # FastAPI 入口，路由注册
│   ├── requirements.txt
│   └── .env                        # API Key（不入库，见下方配置说明）
│
└── mobile/                         # Flutter 客户端
    └── lib/
        ├── main.dart
        ├── constants/
        │   └── api_constants.dart  # API_BASE_URL 编译时注入
        ├── models/
        │   └── recognition_state.dart   # 识别状态 + 品牌别名归一化
        ├── screens/
        │   ├── camera_screen.dart        # 拍照 / 选图入口
        │   ├── result_screen.dart        # 识别结果 + 决策卡片 + 属性编辑
        │   ├── price_compare_screen.dart # 跨平台比价
        │   ├── price_history_screen.dart # 历史价格走势
        │   ├── product_list_screen.dart  # 商品列表 + 自然语言筛选
        │   ├── product_detail_screen.dart# 商品详情 + AI 分析
        │   └── model_search_screen.dart  # 型号补全搜索（全屏方案）
        ├── services/
        │   └── api_service.dart    # Dio 封装，统一超时配置
        └── widgets/
            ├── glass_card.dart     # Liquid Glass 风格组件库
            └── ai_loading_animations.dart
```

---

## 环境要求

| 工具 | 版本要求 |
|------|---------|
| Python | 3.9 + |
| Flutter | 3.x（推荐 3.19+） |
| Dart | 3.x |
| Android SDK | API 21+（Android 5.0） |

---

## 本地启动

### 1. 后端

```bash
cd backend

# 创建虚拟环境（Windows）
python -m venv venv
venv\Scripts\activate

# macOS / Linux
python3 -m venv venv
source venv/bin/activate

# 安装依赖
pip install -r requirements.txt

# 配置 API Key（见下方说明）
cp .env.example .env   # 或直接新建 .env

# 启动
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

后端启动后访问 `http://localhost:8000/docs` 可查看 Swagger 接口文档。

### 2. 前端

```bash
cd mobile

# 安装依赖
flutter pub get

# 连接 Android 设备或启动模拟器，然后运行
# 将 YOUR_LOCAL_IP 替换为运行后端的机器局域网 IP（不能用 localhost，手机需访问电脑）
flutter run --dart-define=API_BASE_URL=http://YOUR_LOCAL_IP:8000/api
```

查看本机局域网 IP：
- Windows：`ipconfig` → 找到 IPv4 地址
- macOS / Linux：`ifconfig` → 找到 en0 的 inet 地址

### 3. 打包 APK（Android）

```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=http://YOUR_LOCAL_IP:8000/api
# 输出：build/app/outputs/flutter-apk/app-release.apk
```

---

## 环境变量配置（`.env`）

在 `backend/` 目录下新建 `.env` 文件，填入以下内容：

```env
# 方案一：火山引擎豆包（推荐）
VOLC_API_KEY=你的火山引擎API Key
VOLC_EP=你的模型Endpoint ID

# 方案二：DeepSeek（备用，注释掉火山引擎配置后生效）
# DEEPSEEK_API_KEY=你的DeepSeek API Key
```

**优先级**：`VOLC_API_KEY + VOLC_EP` 同时存在时使用火山引擎；否则使用 `DEEPSEEK_API_KEY`。

火山引擎控制台：[https://console.volcengine.com/ark](https://console.volcengine.com/ark)
- 需要开通支持图片输入的视觉模型（如 `doubao-vision-pro-32k`）
- `VOLC_EP` 填写模型的 Endpoint ID

---

## 最小功能验证用例

按以下路径操作可快速验证三大核心功能：

### 用例 1：拍照识物 → 决策卡片 → 商品列表

1. 打开 App，点击拍照按钮，拍摄任意保温杯 / 运动鞋 / T恤
2. 等待 AI 识别（约 5-10 秒），查看识别结果页的品类标签
3. 点击「同类商品比价」，进入按价格升序排列的商品列表
4. 在顶部输入框输入「100元以内旗舰店」，点击「筛选」
5. 验证：列表刷新，价格筛选 chip 出现，只显示官方旗舰店且价格 ≤100 元的商品

### 用例 2：识别出型号 → 跨平台比价

1. 拍摄或上传一张品牌耳机 / 手机的清晰照片（确保型号可见）
2. AI 识别后若识别出具体型号，页面自动跳转至跨平台比价页
3. 验证：顶部显示商品名和全局最低价，可切换京东 / 天猫 / 拼多多 / 唯品会 Tab
4. 若识别失败（显示决策卡片），点击页面中部药丸「知道具体型号？」，手动输入型号后跳转比价

### 用例 3：属性标签编辑 → 搜索结果联动

1. 识别出保温杯后，点击品牌标签（如「膳魔师」）
2. 标签原地展开为输入框，将品牌修改为「富光」，按回车
3. 点击「同类商品比价」
4. 验证：商品列表页顶部横幅显示「品牌：富光」，列表内容更新为富光品牌商品

### 用例 4：自然语言筛选（价格区间）

1. 进入任意商品列表页
2. 在筛选框输入「120到150元」，点击「筛选」
3. 验证：顶部出现「120~150元 ×」筛选 chip，商品价格均在此区间内

### 用例 5：历史价格走势（数码类目）

1. 拍摄耳机 / 手机 / 电脑外设类商品
2. 在识别结果页查看是否出现「历史价格走势」决策卡片（仅数码类目显示）
3. 点击该卡片，进入走势页
4. 验证：显示 180 天折线图，标注历史最高价（红点）、最低价（绿点）、当前价格（蓝点），底部显示 AI 购买时机结论

---

## API 接口说明

完整 Swagger 文档访问：`http://localhost:8000/docs`

### POST `/api/recognize` — 商品识别

请求：`multipart/form-data`，字段 `file`（图片文件）

响应示例：

```json
{
  "category": "保温杯",
  "brand": "膳魔师",
  "model": null,
  "has_specific_model": false,
  "color": "白色",
  "attributes": { "style": "简约便携" },
  "keywords": ["保温杯", "膳魔师", "白色"],
  "confidence": 0.92,
  "action_cards": [
    { "id": "c1", "emoji": "💰", "label": "同类商品比价", "action": "sort_by_price", "keywords_append": [] },
    { "id": "c2", "emoji": "🛡️", "label": "只看官方旗舰店", "action": "filter_official", "keywords_append": [] },
    { "id": "c3", "emoji": "🔍", "label": "相似商品推荐", "action": "similar_style", "keywords_append": [] }
  ]
}
```

### POST `/api/search` — 商品搜索

请求体：

```json
{
  "keywords": ["保温杯", "膳魔师"],
  "sort_by": "price_asc",
  "brand": "膳魔师",
  "shop_type": "官方旗舰店",
  "min_price": null,
  "max_price": 200,
  "min_rating": null,
  "color": null
}
```

响应：`{ "items": [ ...商品列表... ] }`

### POST `/api/filter/nl` — 自然语言筛选解析

请求体：`{ "query": "300元以内旗舰店" }`

响应示例：

```json
{
  "max_price": 300,
  "min_price": null,
  "shop_type": "官方旗舰店",
  "sort_by": null,
  "min_rating": null,
  "brand": null,
  "color": null
}
```

### GET `/api/suggest?q={keyword}` — 型号补全

响应示例：

```json
{
  "code": 0,
  "data": {
    "suggestions": ["Redmi Turbo 4 Pro", "Redmi Turbo 3"]
  }
}
```

---

## 架构设计

```
┌─────────────────────────────────────────────────────┐
│                   Flutter 客户端                      │
│                                                       │
│  CameraScreen → ResultScreen → PriceCompareScreen    │
│                      ↓                               │
│              ProductListScreen                       │
│                      ↓                               │
│              ProductDetailScreen                     │
└──────────────────────┬──────────────────────────────┘
                       │ HTTP (Dio, JSON)
                       │ API_BASE_URL 编译时注入
┌──────────────────────▼──────────────────────────────┐
│                FastAPI 后端                           │
│                                                       │
│  /api/recognize ──→ AIService                        │
│                       └──→ 火山引擎视觉模型 (VLM)    │
│                                                       │
│  /api/search    ──→ ProductService                   │
│                       └──→ products.json (Mock数据)  │
│                                                       │
│  /api/filter/nl ──→ NLPService                       │
│                       └──→ 火山引擎豆包 (文本模型)   │
│                                                       │
│  /api/suggest   ──→ ProductService.suggest()         │
└─────────────────────────────────────────────────────┘
```

**AI 模块可插拔**：`ai_service.py` 通过环境变量切换 API endpoint，支持火山引擎 / DeepSeek / 任意兼容 OpenAI SDK 的服务，无需修改业务代码。

**数据源模块独立**：`product_service.py` 从 `data/products.json` 读取数据，替换为真实电商 API 只需修改 `_load_products()` 方法。

---

## 商品模拟数据说明

数据文件：`backend/data/products.json`

- 3000+ 条商品记录
- 6 大类目：保温杯 / 运动鞋 / 手机 / 耳机 / T恤卫衣 / 无线鼠标
- 4 大平台：京东 / 天猫 / 拼多多 / 唯品会
- 品牌覆盖：膳魔师 / Stanley / 耐克 / 阿迪达斯 / 苹果 / 华为 / 小米 / 罗技 / 雷蛇 等
- 字段：`id` / `name` / `brand` / `model` / `category` / `price` / `platform` / `shop_type` / `rating` / `sales` / `image_url` / `url` / `color` / `risk_level`

跨平台比价数据（`price_compare_screen.dart` 使用）为独立 Mock，按型号组织，用于演示跨平台价格对比功能。

---

## 依赖说明

### 后端（`backend/requirements.txt`）

| 包 | 用途 |
|----|------|
| fastapi | Web 框架 |
| uvicorn | ASGI 服务器 |
| openai | AI SDK（兼容火山引擎 / DeepSeek） |
| python-dotenv | 环境变量加载 |
| python-multipart | 文件上传支持 |

### 前端（`mobile/pubspec.yaml`）

| 包 | 用途 |
|----|------|
| dio | HTTP 客户端 |
| image_picker | 相册选图 |
| camera | 相机实时取景 |
| cached_network_image | 商品图片缓存加载 |
| fl_chart | 历史价格走势折线图 |
| google_fonts | 字体 |

---

## 项目分工

本项目为个人独立开发，所有模块均由一人完成：

- 后端架构设计与实现（FastAPI + 4 个 API 模块）
- AI Prompt 工程（识别 Prompt / NLP 筛选 Prompt / 品牌归一化）
- Flutter 客户端全部页面开发（7 个页面）
- Mock 数据集设计与数据质量修复
- UI 设计（Liquid Glass 风格组件库）
- 全程使用 Cursor + claude-sonnet-4-6 AI 辅助编码
