from typing import Any, Dict

from fastapi import APIRouter
from pydantic import BaseModel

from app.services.nlp_service import nlp_service

router = APIRouter()


class NLFilterRequest(BaseModel):
    text: str


@router.post("/filter/nl")
async def natural_language_filter(request: NLFilterRequest) -> Dict[str, Any]:
    parsed = nlp_service.parse_natural_language_filter(request.text)
    return {
        "code": 0,
        "data": parsed,
        "message": ""
    }


@router.post("/filter/apply")
async def apply_filters(filters: dict) -> Dict[str, Any]:
    return {
        "code": 0,
        "data": {
            "applied_filters": filters,
            "filtered_count": 32,
            "products": []
        },
        "message": "筛选应用成功"
    }
