from fastapi import APIRouter
from pydantic import BaseModel
from typing import Optional, List, Dict, Any
from app.services.product_service import product_service

router = APIRouter()


class SearchRequest(BaseModel):
    keywords: List[str]
    filters: Optional[Dict[str, Any]] = None
    sort_by: str = "recommended"

    min_price: Optional[float] = None
    max_price: Optional[float] = None
    min_rating: Optional[float] = None
    shop_type: Optional[str] = None
    color: Optional[str] = None
    brand: Optional[str] = None


class DiscoveryRequest(BaseModel):
    mode: str
    base_product: Dict[str, Any]
    limit: int = 12


class PriceBandsRequest(BaseModel):
    keywords: List[str]
    filters: Optional[Dict[str, Any]] = None


class CompareRequest(BaseModel):
    category: str
    brand: Optional[str] = None
    model: Optional[str] = None


@router.post("/search")
async def search_products(request: SearchRequest) -> Dict[str, Any]:
    print(f"=== 后端收到搜索请求 ===")
    print(f"keywords: {request.keywords}")
    print(f"color: {request.color}")
    print(f"shop_type: {request.shop_type}")

    filters = request.filters or {}

    if request.min_price is not None:
        filters["min_price"] = request.min_price
    if request.max_price is not None:
        filters["max_price"] = request.max_price
    if request.min_rating is not None:
        filters["min_rating"] = request.min_rating
    if request.shop_type:
        filters["shop_type"] = request.shop_type
    if request.brand:
        filters["brand"] = request.brand
    if request.color:
        filters["color"] = request.color

    result = product_service.search_products(
        keywords=request.keywords,
        filters=filters,
        sort_by=request.sort_by,
    )

    print(f"搜索结果: {result.get('total', 0)}条")

    return {
        "code": 0,
        "data": result,
        "message": "搜索成功"
    }


@router.post("/search/discovery")
async def discovery_search(request: DiscoveryRequest) -> Dict[str, Any]:
    items = product_service.get_discovery_by_mode(
        mode=request.mode,
        base_product=request.base_product,
        limit=request.limit,
    )

    return {
        "code": 0,
        "data": {
            "total": len(items),
            "items": items,
        },
        "message": "探索推荐成功"
    }


@router.post("/search/compare")
async def compare_products(request: CompareRequest) -> Dict[str, Any]:
    print("=== 后端收到跨平台比价请求 ===")
    print(f"category: {request.category}, brand: {request.brand}, model: {request.model}")

    result = product_service.compare_products(
        category=request.category,
        brand=request.brand or "",
        model=request.model or "",
    )

    print(f"比价结果: {result.get('total', 0)}条")

    return {
        "code": 0,
        "data": result,
        "message": "跨平台比价成功"
    }


@router.post("/search/price-bands")
async def get_price_bands(request: PriceBandsRequest) -> Dict[str, Any]:
    print(f"=== 后端收到价格区间请求 ===")
    print(f"keywords: {request.keywords}")
    
    price_bands = product_service.generate_price_bands(
        keywords=request.keywords,
        filters=request.filters,
    )

    print(f"生成价格区间: {len(price_bands)}个")

    return {
        "code": 0,
        "data": {
            "price_bands": price_bands,
        },
        "message": "价格区间生成成功"
    }
