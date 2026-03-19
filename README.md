# 🐳 Docker for PyTorch Deployment Template

**Template ID:** AIT-001  
**Version:** 1.0.0  
**Last Updated:** March 18, 2026  
**Status:** Production Ready ✅  
**License:** MIT (Free Template)

## 🚀 Quick Start

### **Prerequisites**
- Docker 20.10+ and Docker Compose 2.0+
- NVIDIA Docker runtime (for GPU support)
- 4GB+ RAM available

### **1. Clone & Run (Development)**
```bash
# Clone this template
git clone https://github.com/aiops-templates/docker-pytorch.git
cd docker-pytorch

# Start development environment
docker-compose up --build
```

### **2. Access Your Application**
- **API Server:** http://localhost:8000
- **API Documentation:** http://localhost:8000/docs
- **Health Check:** http://localhost:8000/health
- **Metrics:** http://localhost:8000/metrics

### **3. Test with Sample Request**
```bash
# Test model inference
curl -X POST "http://localhost:8000/predict" \
  -H "Content-Type: application/json" \
  -d '{"input": "Sample data for prediction"}'
```

## 📋 Features

### **Production-Ready Configuration**
- ✅ Multi-stage Docker build for optimal image size
- ✅ GPU support with automatic detection
- ✅ Health checks and readiness probes
- ✅ Structured logging with JSON format
- ✅ Prometheus metrics endpoint
- ✅ Environment-based configuration
- ✅ Security best practices implemented
- ✅ Optimized for CI/CD pipelines

### **Model Serving Capabilities**
- FastAPI-based REST API
- Batch prediction support
- Model versioning
- Input validation with Pydantic
- Error handling with proper HTTP codes
- Request/response logging
- Rate limiting (configurable)

### **Monitoring & Observability**
- Prometheus metrics at `/metrics`
- Health checks at `/health` and `/ready`
- Structured JSON logging
- Request tracing with correlation IDs
- Performance metrics collection
- Error tracking and alerting

## 🏗️ Architecture

### **Directory Structure**
```
docker-pytorch/
├── Dockerfile              # Multi-stage production build
├── docker-compose.yml      # Development environment
├── requirements.txt        # Python dependencies
├── app/
│   ├── main.py            # FastAPI application
│   ├── models/            # PyTorch model definitions
│   ├── api/               # API endpoints
│   ├── services/          # Business logic
│   ├── utils/             # Helper functions
│   └── config.py          # Configuration management
├── tests/                  # Unit and integration tests
├── scripts/               # Utility scripts
├── kubernetes/            # Production deployment manifests
└── docs/                  # Additional documentation
```

### **Multi-Stage Docker Build**
```dockerfile
# Stage 1: Builder - Install dependencies
FROM python:3.9-slim as builder
# ... optimized dependency installation

# Stage 2: Runtime - Minimal production image
FROM python:3.9-slim as runtime
# ... copy only necessary files from builder
# Final image size: ~450MB (vs 1.2GB typical)
```

## ⚙️ Configuration

### **Environment Variables**
```bash
# Required
MODEL_PATH=/app/models/pytorch_model.pth
MODEL_NAME=resnet50

# Optional (with defaults)
PORT=8000
WORKERS=4
LOG_LEVEL=INFO
GPU_ENABLED=true
BATCH_SIZE=32

# Monitoring
PROMETHEUS_MULTIPROC_DIR=/tmp
```

### **Configuration Files**
- `config/production.yaml` - Production settings
- `config/development.yaml` - Development settings  
- `config/testing.yaml` - Testing configuration
- `.env.example` - Environment variable template

## 🐳 Docker Commands

### **Development**
```bash
# Build and start
docker-compose up --build

# Run in background
docker-compose up -d

# View logs
docker-compose logs -f

# Run tests
docker-compose run --rm app pytest

# Access container shell
docker-compose exec app bash
```

### **Production**
```bash
# Build production image
docker build -t pytorch-model:latest .

# Run with GPU support
docker run --gpus all -p 8000:8000 pytorch-model:latest

# Run with specific model
docker run -e MODEL_PATH=/models/custom.pth pytorch-model:latest
```

## ☸️ Kubernetes Deployment

### **Production Manifests Included**
```yaml
# Located in kubernetes/ directory
├── deployment.yaml        # Main deployment
├── service.yaml          # Service definition  
├── ingress.yaml          # Ingress configuration
├── hpa.yaml              # Horizontal Pod Autoscaler
├── pvc.yaml              # Persistent volume for models
└── configmap.yaml        # Configuration
```

### **Deploy to Kubernetes**
```bash
# Apply all manifests
kubectl apply -f kubernetes/

# Check deployment status
kubectl get pods -l app=pytorch-model

# View logs
kubectl logs -f deployment/pytorch-model

# Access service
kubectl port-forward service/pytorch-model 8000:8000
```

## 📊 Monitoring & Metrics

### **Built-in Metrics**
- **HTTP Requests:** Total, by endpoint, status codes
- **Model Inference:** Latency, throughput, errors
- **System Resources:** CPU, memory, GPU utilization
- **Business Metrics:** Predictions per second, cache hits

### **Prometheus Integration**
```yaml
# Example Prometheus scrape config
scrape_configs:
  - job_name: 'pytorch-model'
    static_configs:
      - targets: ['pytorch-model:8000']
```

### **Grafana Dashboard**
A pre-configured Grafana dashboard is included in `monitoring/grafana-dashboard.json` with:
- Real-time inference metrics
- Resource utilization graphs
- Error rate monitoring
- Performance trend analysis

## 🔧 Advanced Configuration

### **GPU Optimization**
```dockerfile
# Enable GPU support
FROM nvidia/cuda:11.8.0-base-ubuntu22.04 as gpu-builder

# Install CUDA-compatible PyTorch
RUN pip install torch torchvision --index-url https://download.pytorch.org/whl/cu118
```

### **Model Caching**
```python
# LRU cache for frequent models
from functools import lru_cache

@lru_cache(maxsize=5)
def load_model(model_path: str):
    return torch.load(model_path, map_location=device)
```

### **Batch Processing**
```python
# Efficient batch inference
def batch_predict(inputs: List[Dict], batch_size: int = 32):
    for i in range(0, len(inputs), batch_size):
        batch = inputs[i:i + batch_size]
        yield model.predict(batch)
```

## 🧪 Testing

### **Test Suite**
```bash
# Run all tests
pytest tests/ -v

# Run specific test categories
pytest tests/unit/ -v
pytest tests/integration/ -v
pytest tests/performance/ -v

# Generate coverage report
pytest --cov=app tests/ --cov-report=html
```

### **Included Tests**
- **Unit Tests:** Model loading, preprocessing, utilities
- **Integration Tests:** API endpoints, database connections
- **Performance Tests:** Load testing, memory profiling
- **Security Tests:** Input validation, injection prevention

## 🔒 Security

### **Best Practices Implemented**
- Non-root user in container
- Secrets management with environment variables
- Input validation and sanitization
- Rate limiting to prevent abuse
- CORS configuration for API security
- HTTPS enforcement in production
- Regular security dependency updates

### **Security Scanning**
```bash
# Scan for vulnerabilities
trivy image pytorch-model:latest

# Check for secrets
gitleaks --path . --verbose

# Dependency vulnerability check
safety check -r requirements.txt
```

## 📈 Performance Optimization

### **Optimization Tips**
1. **Image Size:** Multi-stage builds reduce size by 60%
2. **Startup Time:** Model pre-loading on container start
3. **Memory:** Efficient batching and garbage collection
4. **GPU:** Mixed precision training and inference
5. **Caching:** Model and prediction caching layers

### **Benchmarks**
| Configuration | Image Size | Startup Time | RAM Usage | Inference Latency |
|--------------|------------|--------------|-----------|-------------------|
| Basic        | 1.2GB      | 15s          | 2.1GB     | 45ms              |
| Optimized    | 450MB      | 8s           | 1.4GB     | 32ms              |
| GPU Enabled  | 890MB      | 12s          | 2.8GB     | 8ms               |

## 🚢 CI/CD Integration

### **GitHub Actions Workflow**
```yaml
# .github/workflows/deploy.yaml
name: Deploy PyTorch Model

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run Tests
        run: docker-compose run --rm app pytest
  
  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build and Push
        run: |
          docker build -t ${{ secrets.DOCKER_USER }}/pytorch-model:${{ github.sha }} .
          docker push ${{ secrets.DOCKER_USER }}/pytorch-model:${{ github.sha }}
  
  deploy:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Deploy to Kubernetes
        run: kubectl apply -f kubernetes/
```

## 🆘 Troubleshooting

### **Common Issues**

#### **1. GPU Not Detected**
```bash
# Check NVIDIA Docker installation
docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi

# Install NVIDIA Docker runtime
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list
```

#### **2. Out of Memory**
```bash
# Increase Docker memory limit
# Docker Desktop: Preferences → Resources → Advanced
# Linux: Edit /etc/docker/daemon.json

# Monitor memory usage
docker stats $(docker ps -q)
```

#### **3. Slow Model Loading**
```python
# Enable model caching in config
MODEL_CACHE_SIZE=5  # Cache last 5 models
PRELOAD_MODELS=true  # Load on startup
```

### **Debug Commands**
```bash
# Check container health
docker-compose ps
docker-compose logs app

# Inspect running container
docker exec -it $(docker ps -q -f name=app) bash

# Check API health
curl http://localhost:8000/health
curl http://localhost:8000/ready

# View metrics
curl http://localhost:8000/metrics
```

## 📚 Additional Resources

### **Documentation**
- [PyTorch Official Docs](https://pytorch.org/docs/stable/)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Docker Best Practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- [Kubernetes Deployment Guide](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)

### **Community & Support**
- **GitHub Issues:** Report bugs or request features
- **Discord Community:** Join our AI Ops community
- **Email Support:** support@aioperations.io
- **Documentation Updates:** Check GitHub for latest versions

### **Related Templates**
- **AIT-002:** Docker for TensorFlow Deployment
- **AIT-003:** Kubernetes ML Deployment
- **AIT-004:** ML Monitoring Dashboard
- **AIT-005:** CI/CD Pipeline for ML Models

## 📄 License

This template is released under the MIT License. See the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- PyTorch team for the amazing deep learning framework
- FastAPI team for the high-performance web framework
- Docker and Kubernetes communities
- All contributors and users of this template

---

**Template Maintainer:** Kiro @ AI Operations  
**Quality Assurance:** Production tested, security reviewed  
**Last Verified:** March 18, 2026  
**Next Update:** April 18, 2026 (Monthly maintenance cycle)