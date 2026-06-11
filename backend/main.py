from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api import recognize, search, filter, suggest

app = FastAPI(
    title="Snap Price Shopping Assistant API",
    description="AI拍照识物与智能比价购物助手",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(recognize.router, prefix="/api", tags=["recognize"])
app.include_router(search.router, prefix="/api", tags=["search"])
app.include_router(filter.router, prefix="/api", tags=["filter"])
app.include_router(suggest.router, prefix="/api", tags=["suggest"])
app.include_router(filter.router, prefix="/api", tags=["filter"])

@app.get("/")
async def root():
    return {
        "code": 0,
        "data": {
            "service": "Snap Price Shopping Assistant",
            "version": "1.0.0",
            "status": "running"
        },
        "message": "success"
    }

@app.get("/health")
async def health():
    return {
        "code": 0,
        "data": {"status": "healthy"},
        "message": "success"
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
