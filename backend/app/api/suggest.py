from fastapi import APIRouter, Query
from app.services.product_service import product_service

router = APIRouter()


@router.get("/suggest")
async def suggest_models(
    q: str = Query("", max_length=50),
    category: str = Query("", max_length=50),
) -> dict:
    """型号补全接口：仅基于比价库 model 字段。"""
    models = product_service.list_price_compare_models(
        category=category.strip(),
        query=q.strip(),
        limit=20,
    )

    return {
        "code": 0,
        "data": {
            "suggestions": [item["label"] for item in models],
            "models": models,
        },
        "message": "补全成功"
    }
