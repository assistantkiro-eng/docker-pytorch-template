# 🧪 Testing Guide - PyTorch Model Deployment Template

## 📋 Overview

This document outlines the testing strategy and procedures for the PyTorch Model Deployment Template. All templates must pass comprehensive testing before release.

## 🎯 Testing Philosophy

**Quality First:** Every template must be production-ready and thoroughly tested.

**Automation:** Tests should be automated and run in CI/CD pipelines.

**Comprehensive:** Cover unit, integration, performance, and security testing.

**Realistic:** Test with realistic data and scenarios.

## 🏗️ Test Structure

### **Test Directory Layout**
```
tests/
├── unit/                    # Unit tests
│   ├── test_models.py      # Model tests
│   ├── test_services.py    # Service tests
│   ├── test_utils.py       # Utility tests
│   └── test_config.py      # Configuration tests
├── integration/            # Integration tests
│   ├── test_api.py        # API endpoint tests
│   ├── test_database.py   # Database integration
│   └── test_cache.py      # Cache integration
├── performance/           # Performance tests
│   ├── test_load.py       # Load testing
│   ├── test_stress.py     # Stress testing
│   └── test_scalability.py # Scalability testing
├── security/              # Security tests
│   ├── test_input.py      # Input validation
│   └── test_auth.py       # Authentication tests
└── e2e/                   # End-to-end tests
    └── test_deployment.py # Full deployment test
```

## 🧪 Test Categories

### **1. Unit Tests**
Test individual components in isolation.

**Coverage Requirements:**
- Models: 90%+
- Services: 85%+
- Utilities: 95%+
- Configuration: 100%

**Example Test:**
```python
def test_model_loading():
    """Test that model loads correctly"""
    service = ModelService(model_path="test_model.pth")
    service.load_model()
    assert service.model is not None
    assert service.device in ["cpu", "cuda"]
```

### **2. Integration Tests**
Test interactions between components.

**Coverage Requirements:**
- API endpoints: 100%
- Database operations: 90%
- Cache operations: 90%
- External services: 80%

**Example Test:**
```python
def test_predict_endpoint():
    """Test prediction API endpoint"""
    client = TestClient(app)
    response = client.post("/api/v1/predict", json={"input": "test"})
    assert response.status_code == 200
    assert "prediction" in response.json()
```

### **3. Performance Tests**
Test system performance under load.

**Performance Targets:**
- API latency: <100ms (p95)
- Throughput: >100 req/sec
- Memory usage: <2GB
- Startup time: <10s

**Example Test:**
```python
def test_concurrent_requests():
    """Test handling concurrent requests"""
    with ThreadPoolExecutor(max_workers=50) as executor:
        futures = [
            executor.submit(make_prediction_request)
            for _ in range(100)
        ]
        results = [f.result() for f in futures]
        assert all(r.status_code == 200 for r in results)
```

### **4. Security Tests**
Test security vulnerabilities.

**Security Requirements:**
- Input validation: 100%
- Authentication: 100%
- Rate limiting: Working
- CORS: Properly configured

**Example Test:**
```python
def test_sql_injection_prevention():
    """Test SQL injection prevention"""
    malicious_input = "test'; DROP TABLE users; --"
    response = client.post("/api/v1/search", json={"query": malicious_input})
    # Should handle gracefully, not crash
    assert response.status_code in [400, 422]
```

### **5. End-to-End Tests**
Test complete deployment workflow.

**E2E Requirements:**
- Docker build: Success
- Docker run: Success
- API accessibility: Success
- Health checks: Passing

**Example Test:**
```python
def test_full_deployment():
    """Test complete deployment from Docker to API"""
    # Build image
    subprocess.run(["docker", "build", "-t", "test-model", "."])
    
    # Run container
    subprocess.run(["docker", "run", "-d", "-p", "8000:8000", "test-model"])
    
    # Wait for startup
    time.sleep(10)
    
    # Test API
    response = requests.get("http://localhost:8000/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"
```

## 🚀 Running Tests

### **Local Development**
```bash
# Run all tests
pytest tests/ -v

# Run specific test category
pytest tests/unit/ -v
pytest tests/integration/ -v
pytest tests/performance/ -v

# Run with coverage
pytest --cov=app tests/ --cov-report=html

# Run specific test file
pytest tests/unit/test_models.py -v

# Run specific test function
pytest tests/unit/test_models.py::test_model_loading -v
```

### **Docker Environment**
```bash
# Run tests in Docker
docker-compose run --rm app pytest tests/ -v

# Run tests with coverage in Docker
docker-compose run --rm app pytest --cov=app tests/ --cov-report=html
```

### **CI/CD Pipeline**
```yaml
# Example GitHub Actions workflow
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run Tests
        run: |
          docker-compose run --rm app pytest tests/ -v
          docker-compose run --rm app pytest --cov=app tests/ --cov-report=html
```

## 📊 Test Coverage Requirements

### **Minimum Coverage Thresholds**
```yaml
Overall Coverage: 85%
Critical Components: 95%
  - Model loading: 100%
  - API endpoints: 100%
  - Error handling: 100%
  - Configuration: 100%

Important Components: 90%
  - Business logic: 90%
  - Data processing: 90%
  - Utility functions: 95%

Other Components: 80%
  - Helper functions: 80%
  - CLI commands: 80%
```

### **Coverage Reports**
Generate coverage reports with:
```bash
# HTML report (view in browser)
pytest --cov=app tests/ --cov-report=html
open htmlcov/index.html

# XML report (for CI/CD)
pytest --cov=app tests/ --cov-report=xml

# Console report
pytest --cov=app tests/ --cov-report=term
```

## 🔧 Test Configuration

### **pytest.ini**
```ini
[pytest]
testpaths = tests
python_files = test_*.py
python_classes = Test*
python_functions = test_*
addopts = -v --strict-markers --disable-warnings
markers =
    unit: Unit tests
    integration: Integration tests
    performance: Performance tests
    security: Security tests
    e2e: End-to-end tests
    slow: Slow running tests
```

### **conftest.py**
```python
import pytest
from fastapi.testclient import TestClient
from app.main import app

@pytest.fixture
def client():
    """Test client fixture"""
    return TestClient(app)

@pytest.fixture
def sample_input():
    """Sample input data fixture"""
    return {"input": "sample data"}

@pytest.fixture(autouse=True)
def cleanup():
    """Cleanup after tests"""
    yield
    # Cleanup code here
```

## 🎭 Mocking and Fixtures

### **Common Mocks**
```python
# Mock external services
@pytest.fixture
def mock_redis(mocker):
    return mocker.patch("app.services.cache_service.redis.Redis")

# Mock model loading
@pytest.fixture  
def mock_model(mocker):
    mock = mocker.MagicMock()
    mocker.patch("torch.load", return_value=mock)
    return mock

# Mock GPU availability
@pytest.fixture
def mock_gpu(mocker):
    mocker.patch("torch.cuda.is_available", return_value=True)
    mocker.patch("torch.cuda.get_device_name", return_value="Tesla V100")
```

### **Test Data Fixtures**
```python
# Sample model data
@pytest.fixture
def sample_model_data():
    return {
        "state_dict": {"layer1.weight": torch.randn(10, 10)},
        "metadata": {"version": "1.0.0", "trained_on": "2024-01-01"}
    }

# Sample API request
@pytest.fixture
def sample_prediction_request():
    return {
        "input": "test data",
        "parameters": {"temperature": 0.7, "top_k": 50}
    }
```

## 📈 Performance Testing

### **Load Testing with Locust**
```python
# locustfile.py
from locust import HttpUser, task, between

class ModelUser(HttpUser):
    wait_time = between(1, 3)
    
    @task
    def predict(self):
        self.client.post("/api/v1/predict", json={"input": "test"})
    
    @task(3)
    def health_check(self):
        self.client.get("/health")
```

**Run Locust:**
```bash
# Start Locust
locust -f locustfile.py

# Access web interface: http://localhost:8089
```

### **Performance Benchmarks**
```python
# tests/performance/test_benchmarks.py
import pytest
import time

@pytest.mark.performance
def test_inference_latency():
    """Benchmark inference latency"""
    service = ModelService()
    service.load_model()
    
    latencies = []
    for _ in range(100):
        start = time.time()
        service.predict("test input")
        latencies.append(time.time() - start)
    
    p95 = sorted(latencies)[int(0.95 * len(latencies))]
    assert p95 < 0.1  # 100ms p95 latency
```

## 🔒 Security Testing

### **OWASP Top 10 Tests**
```python
# tests/security/test_owasp.py
import pytest

@pytest.mark.security
class TestOWASP:
    
    def test_sql_injection(self, client):
        """Test SQL injection prevention"""
        payloads = [
            "' OR '1'='1",
            "'; DROP TABLE users; --",
            "1' UNION SELECT * FROM users --"
        ]
        
        for payload in payloads:
            response = client.post("/api/v1/search", json={"query": payload})
            assert response.status_code != 500  # Should not crash
            assert "error" not in response.json().get("message", "").lower()
    
    def test_xss(self, client):
        """Test XSS prevention"""
        xss_payload = "<script>alert('xss')</script>"
        response = client.post("/api/v1/process", json={"data": xss_payload})
        # Response should be sanitized
        assert "<script>" not in str(response.content)
```

### **Rate Limiting Tests**
```python
@pytest.mark.security
def test_rate_limiting(client):
    """Test rate limiting"""
    responses = []
    for _ in range(110):  # Over limit
        response = client.post("/api/v1/predict", json={"input": "test"})
        responses.append(response.status_code)
    
    # First 100 should succeed, next 10 should be rate limited
    assert responses[:100].count(200) == 100
    assert responses[100:].count(429) >= 8  # Most should be rate limited
```

## 🐳 Docker Testing

### **Docker Build Tests**
```python
# tests/e2e/test_docker.py
import docker
import pytest

@pytest.mark.e2e
@pytest.mark.slow
class TestDocker:
    
    def test_docker_build(self):
        """Test Docker image builds successfully"""
        client = docker.from_env()
        image, _ = client.images.build(path=".", tag="test-model")
        assert image is not None
    
    def test_docker_run(self):
        """Test Docker container runs successfully"""
        client = docker.from_env()
        container = client.containers.run(
            "test-model",
            ports={'8000/tcp': 8000},
            detach=True
        )
        
        try:
            # Wait for startup
            import time
            time.sleep(10)
            
            # Test health endpoint
            import requests
            response = requests.get("http://localhost:8000/health")
            assert response.status_code == 200
            assert response.json()["status"] == "healthy"
        finally:
            container.stop()
            container.remove()
```

### **Docker Compose Tests**
```python
@pytest.mark.e2e
@pytest.mark.slow  
def test_docker_compose():
    """Test full docker-compose setup"""
    import subprocess
    import time
    
    # Start services
    subprocess.run(["docker-compose", "up", "-d"])
    time.sleep(30)  # Wait for all services
    
    try:
        # Test all services
        services = ["app", "redis", "postgres", "prometheus", "grafana"]
        for service in services:
            result = subprocess.run(
                ["docker-compose", "ps", service],
                capture_output=True,
                text=True
            )
            assert "Up" in result.stdout
    finally:
        # Cleanup
        subprocess.run(["docker-compose", "down", "-v"])
```

## 📝 Test Documentation

### **Test Reports**
Generate comprehensive test reports:

```bash
# Generate HTML test report
pytest tests/ --html=report.html --self-contained-html

# Generate JUnit XML for CI/CD
pytest tests/ --junitxml=report.xml

# Generate Allure reports
pytest tests/ --alluredir=allure-results
allure serve allure-results
```

### **Test Maintenance**
**Weekly:**
- Review test coverage reports
- Update tests for new features
- Remove flaky tests

**Monthly:**
- Review and update performance benchmarks
- Update security test vectors
- Review test documentation

**Quarterly:**
- Major test suite refactoring
- Update testing tools and frameworks
- Review testing strategy

## 🚨 Troubleshooting Tests

### **Common Issues**

#### **1. Tests Hanging**
```bash
# Run with timeout
pytest tests/ --timeout=30

# Debug hanging tests
pytest tests/ -v --tb=short --capture=no
```

#### **2. Flaky Tests**
```python
# Mark flaky tests for retry
@pytest.mark.flaky(reruns=3, reruns_delay=1)
def test_flaky_api():
    response = client.get("/api/v1/unstable")
    assert response.status_code == 200
```

#### **3. Resource Issues**
```python
# Clean up resources in tests
def test_with_resources():
    resource = acquire_resource()
    try:
        # Test code
        assert resource.is_valid()
    finally:
        resource.cleanup()  # Always cleanup
```

#### **4. Test Data Management**
```python
# Use fixtures for test data
@pytest.fixture
def clean_test_data():
    # Setup
    data = create_test_data()
    yield data
    # Teardown
    cleanup_test_data(data)
```

## ✅ Release Checklist

Before releasing a template, ensure:

### **Testing Complete**
- [ ] All unit tests pass (100% critical components)
- [ ] All integration tests pass  
- [ ] Performance tests meet targets
- [ ] Security tests pass
- [ ] End-to-end tests pass
- [ ] Test coverage meets minimum thresholds
- [ ] No flaky tests remain

### **Documentation Updated**
- [ ] TESTING.md updated with new tests
- [ ] README.md includes testing instructions
- [ ] API documentation includes example requests/responses
- [ ] Troubleshooting guide updated

### **Quality Gates**
- [ ] Code review completed
- [ ] Security review completed
- [ ] Performance review completed
- [ ] Documentation review completed
- [ ] Final validation testing completed

## 📞 Support

For testing issues or questions:
- **GitHub Issues:** Report test failures or bugs
- **Documentation:** Check TESTING.md first
- **Community:** Ask in AI Ops Discord
- **Email:** support@aioperations.io

---

**Last Updated:** March 18, 2026  
**Test Suite Version:** 1.0.0  
**Next Review:** April 18, 2026