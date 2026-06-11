from fastapi import APIRouter, File, UploadFile, HTTPException
from app.services.ai_service import ai_service

router = APIRouter()

@router.post("/recognize")
async def recognize_product(image: UploadFile = File(...)):
    try:
        image_bytes = await image.read()

        if not image_bytes:
            raise HTTPException(status_code=400, detail="图片文件为空")

        result = ai_service.recognize_product(image_bytes)

        return {
            "code": 0,
            "data": result,
            "message": "识别成功"
        }
    except ValueError as e:
        return {
            "code": 1,
            "data": None,
            "message": f"识别结果解析失败: {str(e)}"
        }
    except Exception as e:
        return {
            "code": 1,
            "data": None,
            "message": f"识别失败: {str(e)}"
        }


@router.post("/recognize/correct")
async def correct_attribute(attribute: str, value: str):
    return {
        "code": 0,
        "data": {
            "attribute": attribute,
            "old_value": "蓝色",
            "new_value": value,
            "updated": True
        },
        "message": "属性修正成功"
    }
