#!/bin/bash
# Entrypoint script for PyTorch Model Deployment
# Version: 1.0.0

set -e

echo "==========================================="
echo "PyTorch Model Deployment - Starting Up"
echo "==========================================="
echo "Version: 1.0.0"
echo "Environment: ${ENVIRONMENT:-production}"
echo "Model: ${MODEL_NAME:-unknown}"
echo "Port: ${PORT:-8000}"
echo "==========================================="

# Function to wait for dependencies
wait_for_dependency() {
    local host=$1
    local port=$2
    local timeout=${3:-30}
    local interval=${4:-1}
    
    echo "Waiting for $host:$port..."
    
    local start_time=$(date +%s)
    while ! nc -z "$host" "$port" >/dev/null 2>&1; do
        local current_time=$(date +%s)
        local elapsed=$((current_time - start_time))
        
        if [ $elapsed -ge $timeout ]; then
            echo "Timeout waiting for $host:$port after ${timeout}s"
            return 1
        fi
        
        echo "Still waiting for $host:$port... (${elapsed}s)"
        sleep $interval
    done
    
    echo "$host:$port is available!"
}

# Function to check GPU availability
check_gpu() {
    if [ "${GPU_ENABLED:-false}" = "true" ]; then
        echo "Checking GPU availability..."
        
        if command -v nvidia-smi &> /dev/null; then
            echo "NVIDIA GPU detected:"
            nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader
            
            # Check CUDA version
            if python -c "import torch; print(f'PyTorch CUDA available: {torch.cuda.is_available()}')"; then
                echo "CUDA is available for PyTorch"
            else
                echo "WARNING: CUDA is not available for PyTorch"
            fi
        else
            echo "WARNING: GPU enabled but nvidia-smi not found"
            echo "Falling back to CPU mode"
            export GPU_ENABLED=false
        fi
    else
        echo "GPU disabled, using CPU"
    fi
}

# Function to validate model file
validate_model() {
    local model_path="${MODEL_PATH:-/app/models/pytorch_model.pth}"
    
    echo "Validating model file: $model_path"
    
    if [ ! -f "$model_path" ]; then
        echo "WARNING: Model file not found at $model_path"
        
        # Check for sample model
        local sample_path="/app/models/sample_model.pth"
        if [ -f "$sample_path" ]; then
            echo "Using sample model instead"
            export MODEL_PATH="$sample_path"
        else
            echo "ERROR: No model file found and no sample available"
            echo "Please provide a model file or use the sample model"
            return 1
        fi
    else
        echo "Model file found: $(ls -lh "$model_path")"
    fi
    
    return 0
}

# Function to set up directories
setup_directories() {
    echo "Setting up directories..."
    
    # Create necessary directories
    mkdir -p /app/logs
    mkdir -p /app/models
    mkdir -p /app/data
    mkdir -p /app/tmp
    
    # Set permissions
    chmod 755 /app/logs
    chmod 755 /app/models
    chmod 755 /app/data
    chmod 755 /app/tmp
    
    echo "Directories created and permissions set"
}

# Function to load environment
load_environment() {
    echo "Loading environment configuration..."
    
    # Load .env file if it exists
    if [ -f "/app/.env" ]; then
        echo "Loading .env file"
        set -a
        source /app/.env
        set +a
    fi
    
    # Set default values
    export PORT=${PORT:-8000}
    export WORKERS=${WORKERS:-4}
    export LOG_LEVEL=${LOG_LEVEL:-INFO}
    export MODEL_NAME=${MODEL_NAME:-resnet50}
    export MODEL_PATH=${MODEL_PATH:-/app/models/pytorch_model.pth}
    export GPU_ENABLED=${GPU_ENABLED:-false}
    export BATCH_SIZE=${BATCH_SIZE:-32}
    export CACHE_ENABLED=${CACHE_ENABLED:-true}
    export CACHE_TTL=${CACHE_TTL:-300}
    export REDIS_HOST=${REDIS_HOST:-redis}
    export REDIS_PORT=${REDIS_PORT:-6379}
    export DEBUG=${DEBUG:-false}
    export ENVIRONMENT=${ENVIRONMENT:-production}
    
    echo "Environment loaded:"
    echo "  PORT: $PORT"
    echo "  WORKERS: $WORKERS"
    echo "  LOG_LEVEL: $LOG_LEVEL"
    echo "  MODEL_NAME: $MODEL_NAME"
    echo "  MODEL_PATH: $MODEL_PATH"
    echo "  GPU_ENABLED: $GPU_ENABLED"
    echo "  ENVIRONMENT: $ENVIRONMENT"
}

# Function to wait for dependencies
wait_for_dependencies() {
    echo "Checking dependencies..."
    
    # Wait for Redis if cache is enabled
    if [ "${CACHE_ENABLED:-true}" = "true" ]; then
        wait_for_dependency "${REDIS_HOST:-redis}" "${REDIS_PORT:-6379}" 30 || {
            echo "WARNING: Redis not available, disabling cache"
            export CACHE_ENABLED=false
        }
    fi
    
    # Add more dependency checks here as needed
    # wait_for_dependency "postgres" 5432 30
    # wait_for_dependency "minio" 9000 30
    
    echo "Dependencies checked"
}

# Function to run database migrations
run_migrations() {
    if [ "${RUN_MIGRATIONS:-false}" = "true" ]; then
        echo "Running database migrations..."
        
        if command -v alembic &> /dev/null; then
            cd /app && alembic upgrade head
            echo "Migrations completed"
        else
            echo "WARNING: Alembic not found, skipping migrations"
        fi
    fi
}

# Function to preload models
preload_models() {
    if [ "${PRELOAD_MODELS:-true}" = "true" ]; then
        echo "Preloading models..."
        
        # This would be implemented in the application code
        # The flag just indicates the application should preload
        echo "Model preloading enabled"
    fi
}

# Function to start the application
start_application() {
    echo "Starting PyTorch Model API..."
    
    local cmd="uvicorn app.main:app"
    local args="--host 0.0.0.0 --port ${PORT:-8000}"
    
    # Add workers for production
    if [ "${ENVIRONMENT:-production}" = "production" ]; then
        args="$args --workers ${WORKERS:-4}"
    else
        args="$args --reload"
    fi
    
    # Add log level
    args="$args --log-level ${LOG_LEVEL:-info}"
    
    # Add access log if enabled
    if [ "${ACCESS_LOG:-true}" = "true" ]; then
        args="$args --access-log"
    fi
    
    echo "Command: $cmd $args"
    echo "==========================================="
    
    # Start the application
    exec $cmd $args
}

# Main execution
main() {
    echo "Starting PyTorch Model Deployment Container"
    echo "==========================================="
    
    # Load environment
    load_environment
    
    # Setup directories
    setup_directories
    
    # Check GPU
    check_gpu
    
    # Validate model
    validate_model || {
        echo "Model validation failed"
        exit 1
    }
    
    # Wait for dependencies
    wait_for_dependencies
    
    # Run migrations
    run_migrations
    
    # Preload models
    preload_models
    
    # Start application
    start_application
}

# Run main function
main "$@"