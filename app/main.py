"""
PyTorch Model Deployment API
Main FastAPI application for model serving
"""

import logging
from contextlib import asynccontextmanager
from typing import Dict, Any, List

import torch
import numpy as np
from fastapi import FastAPI, HTTPException, Request, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from prometheus_client import make_asgi_app, Counter, Histogram, Gauge
import structlog

from app.config import settings
from app.services.model_service import ModelService
from app.services.cache_service import CacheService
from app.api.v1 import router as api_router
from app.utils.metrics import setup_metrics
from app.utils.logging import configure_logging

# Configure logging
configure_logging()
logger = structlog.get_logger(__name__)

# Prometheus metrics
REQUEST_COUNT = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status"]
)
REQUEST_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency",
    ["method", "endpoint"]
)
MODEL_INFERENCE_LATENCY = Histogram(
    "model_inference_duration_seconds",
    "Model inference latency",
    ["model_name", "model_version"]
)
ACTIVE_REQUESTS = Gauge(
    "http_active_requests",
    "Active HTTP requests"
)
MODEL_LOAD_TIME = Gauge(
    "model_load_time_seconds",
    "Time taken to load model",
    ["model_name"]
)

# Global services
model_service: ModelService = None
cache_service: CacheService = None


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Lifespan context manager for startup/shutdown events
    """
    global model_service, cache_service
    
    # Startup
    logger.info("Starting PyTorch Model API", version="1.0.0")
    
    try:
        # Initialize services
        cache_service = CacheService(
            host=settings.REDIS_HOST,
            port=settings.REDIS_PORT,
            password=settings.REDIS_PASSWORD
        )
        
        model_service = ModelService(
            model_path=settings.MODEL_PATH,
            model_name=settings.MODEL_NAME,
            cache_service=cache_service,
            use_gpu=settings.GPU_ENABLED
        )
        
        # Load model
        load_start = torch.cuda.Event(enable_timing=True) if settings.GPU_ENABLED else None
        load_end = torch.cuda.Event(enable_timing=True) if settings.GPU_ENABLED else None
        
        if settings.GPU_ENABLED:
            load_start.record()
        
        model_service.load_model()
        
        if settings.GPU_ENABLED:
            load_end.record()
            torch.cuda.synchronize()
            load_time = load_start.elapsed_time(load_end) / 1000.0
        else:
            # For CPU, we'd need to time differently
            import time
            start_time = time.time()
            model_service.load_model()
            load_time = time.time() - start_time
        
        MODEL_LOAD_TIME.labels(model_name=settings.MODEL_NAME).set(load_time)
        logger.info("Model loaded successfully", 
                   model_name=settings.MODEL_NAME,
                   load_time=f"{load_time:.2f}s",
                   device="GPU" if settings.GPU_ENABLED else "CPU")
        
        # Warm up model
        if settings.WARMUP_MODEL:
            logger.info("Warming up model")
            dummy_input = torch.randn(1, 3, 224, 224)
            if settings.GPU_ENABLED:
                dummy_input = dummy_input.cuda()
            with torch.no_grad():
                _ = model_service.model(dummy_input)
            logger.info("Model warmup completed")
        
        yield
        
    except Exception as e:
        logger.error("Failed to start application", error=str(e))
        raise
    
    finally:
        # Shutdown
        logger.info("Shutting down PyTorch Model API")
        if cache_service:
            await cache_service.close()
        if model_service and hasattr(model_service.model, 'cpu'):
            model_service.model.cpu()
        torch.cuda.empty_cache() if torch.cuda.is_available() else None


# Create FastAPI app
app = FastAPI(
    title="PyTorch Model Deployment API",
    description="Production-ready API for serving PyTorch models",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json",
    lifespan=lifespan
)

# Add Prometheus metrics app
metrics_app = make_asgi_app()
app.mount("/metrics", metrics_app)

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Add custom middleware for metrics and logging
@app.middleware("http")
async def metrics_middleware(request: Request, call_next):
    """
    Middleware for collecting metrics and logging
    """
    ACTIVE_REQUESTS.inc()
    
    # Start timer for latency measurement
    method = request.method
    endpoint = request.url.path
    
    with REQUEST_LATENCY.labels(method=method, endpoint=endpoint).time():
        try:
            response = await call_next(request)
            REQUEST_COUNT.labels(
                method=method,
                endpoint=endpoint,
                status=response.status_code
            ).inc()
            
            # Log successful request
            logger.info(
                "HTTP request",
                method=method,
                endpoint=endpoint,
                status_code=response.status_code,
                client_ip=request.client.host if request.client else None
            )
            
            return response
            
        except Exception as e:
            # Log error
            logger.error(
                "HTTP request error",
                method=method,
                endpoint=endpoint,
                error=str(e),
                client_ip=request.client.host if request.client else None
            )
            
            REQUEST_COUNT.labels(
                method=method,
                endpoint=endpoint,
                status=500
            ).inc()
            
            raise
            
        finally:
            ACTIVE_REQUESTS.dec()


# Exception handlers
@app.exception_handler(HTTPException)
async def http_exception_handler(request: Request, exc: HTTPException):
    """
    Handle HTTP exceptions
    """
    logger.warning(
        "HTTP exception",
        status_code=exc.status_code,
        detail=exc.detail,
        endpoint=request.url.path
    )
    
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "error": True,
            "message": exc.detail,
            "status_code": exc.status_code
        }
    )


@app.exception_handler(Exception)
async def general_exception_handler(request: Request, exc: Exception):
    """
    Handle general exceptions
    """
    logger.error(
        "Unhandled exception",
        error=str(exc),
        endpoint=request.url.path,
        exc_info=True
    )
    
    return JSONResponse(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        content={
            "error": True,
            "message": "Internal server error",
            "status_code": status.HTTP_500_INTERNAL_SERVER_ERROR
        }
    )


# Include API routers
app.include_router(api_router, prefix="/api/v1")


# Health check endpoints
@app.get("/health", tags=["Health"])
async def health_check():
    """
    Health check endpoint
    """
    health_status = {
        "status": "healthy",
        "version": "1.0.0",
        "model_loaded": model_service is not None and model_service.model is not None,
        "cache_connected": cache_service is not None and await cache_service.is_connected(),
        "gpu_available": torch.cuda.is_available() if settings.GPU_ENABLED else False,
        "timestamp": torch.cuda.get_device_properties(0).name if torch.cuda.is_available() else "CPU"
    }
    
    # Check critical services
    if not health_status["model_loaded"]:
        health_status["status"] = "unhealthy"
        health_status["details"] = "Model not loaded"
    
    return health_status


@app.get("/ready", tags=["Health"])
async def readiness_check():
    """
    Readiness check endpoint
    """
    ready_status = {
        "ready": True,
        "services": {}
    }
    
    # Check model service
    if model_service and model_service.model:
        ready_status["services"]["model"] = "ready"
    else:
        ready_status["services"]["model"] = "not ready"
        ready_status["ready"] = False
    
    # Check cache service
    if cache_service and await cache_service.is_connected():
        ready_status["services"]["cache"] = "ready"
    else:
        ready_status["services"]["cache"] = "not ready"
        ready_status["ready"] = False
    
    return ready_status


@app.get("/", tags=["Root"])
async def root():
    """
    Root endpoint with API information
    """
    return {
        "name": "PyTorch Model Deployment API",
        "version": "1.0.0",
        "description": "Production-ready API for serving PyTorch models",
        "documentation": "/docs",
        "health_check": "/health",
        "metrics": "/metrics",
        "endpoints": {
            "api": "/api/v1",
            "health": "/health",
            "ready": "/ready",
            "docs": "/docs",
            "metrics": "/metrics"
        }
    }


# Model information endpoint
@app.get("/model/info", tags=["Model"])
async def model_info():
    """
    Get information about the loaded model
    """
    if not model_service or not model_service.model:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Model not loaded"
        )
    
    model = model_service.model
    
    info = {
        "name": settings.MODEL_NAME,
        "path": settings.MODEL_PATH,
        "device": str(next(model.parameters()).device),
        "parameters": sum(p.numel() for p in model.parameters()),
        "trainable_parameters": sum(p.numel() for p in model.parameters() if p.requires_grad),
        "architecture": model.__class__.__name__,
        "gpu_enabled": settings.GPU_ENABLED,
        "gpu_available": torch.cuda.is_available(),
        "batch_size": settings.BATCH_SIZE,
        "cache_enabled": settings.CACHE_ENABLED,
        "cache_ttl": settings.CACHE_TTL
    }
    
    if torch.cuda.is_available():
        info.update({
            "gpu_name": torch.cuda.get_device_name(0),
            "gpu_memory_total": torch.cuda.get_device_properties(0).total_memory,
            "gpu_memory_allocated": torch.cuda.memory_allocated(0),
            "gpu_memory_reserved": torch.cuda.memory_reserved(0)
        })
    
    return info


if __name__ == "__main__":
    """
    Run the application directly (for development)
    """
    import uvicorn
    
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=settings.PORT,
        reload=settings.DEBUG,
        workers=settings.WORKERS,
        log_level=settings.LOG_LEVEL.lower()
    )