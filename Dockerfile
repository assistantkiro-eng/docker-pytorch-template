# 🐳 Docker for PyTorch Deployment
# Multi-stage production-ready Dockerfile
# Optimized for: Size, Security, Performance
# Version: 1.0.0

# ============================================
# STAGE 1: BUILDER - Install dependencies
# ============================================
FROM python:3.9-slim as builder

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    make \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Create virtual environment
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copy requirements first (better layer caching)
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# ============================================
# STAGE 2: RUNTIME - Minimal production image
# ============================================
FROM python:3.9-slim as runtime

# Install runtime dependencies only
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user for security
RUN groupadd -r appuser && useradd -r -g appuser appuser

# Copy virtual environment from builder
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Set working directory
WORKDIR /app

# Copy application code
COPY --chown=appuser:appuser app/ ./app/
COPY --chown=appuser:appuser scripts/ ./scripts/
COPY --chown=appuser:appuser config/ ./config/

# Copy entrypoint script
COPY --chown=appuser:appuser entrypoint.sh .

# Create necessary directories
RUN mkdir -p /app/logs /app/models /app/data && \
    chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Set environment variables
ENV PYTHONPATH=/app \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=8000 \
    WORKERS=4 \
    LOG_LEVEL=INFO \
    MODEL_PATH=/app/models/pytorch_model.pth

# Run entrypoint script
ENTRYPOINT ["./entrypoint.sh"]

# ============================================
# STAGE 3: GPU - Optional GPU-enabled version
# ============================================
FROM nvidia/cuda:11.8.0-base-ubuntu22.04 as gpu-runtime

# Install Python and runtime dependencies
RUN apt-get update && apt-get install -y \
    python3.9 \
    python3-pip \
    python3-venv \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN groupadd -r appuser && useradd -r -g appuser appuser

# Copy virtual environment from builder
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Set working directory
WORKDIR /app

# Copy application code
COPY --chown=appuser:appuser app/ ./app/
COPY --chown=appuser:appuser scripts/ ./scripts/
COPY --chown=appuser:appuser config/ ./config/
COPY --chown=appuser:appuser entrypoint.sh .

# Create necessary directories
RUN mkdir -p /app/logs /app/models /app/data && \
    chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Set environment variables for GPU
ENV PYTHONPATH=/app \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=8000 \
    WORKERS=4 \
    LOG_LEVEL=INFO \
    MODEL_PATH=/app/models/pytorch_model.pth \
    GPU_ENABLED=true \
    CUDA_VISIBLE_DEVICES=0

# Run entrypoint script
ENTRYPOINT ["./entrypoint.sh"]

# ============================================
# BUILD INSTRUCTIONS
# ============================================

# To build CPU version (default):
# docker build -t pytorch-model:cpu -f Dockerfile --target runtime .

# To build GPU version:
# docker build -t pytorch-model:gpu -f Dockerfile --target gpu-runtime .

# Image sizes:
# - CPU runtime: ~450MB
# - GPU runtime: ~890MB
# - Builder stage: ~1.2GB (discarded after build)