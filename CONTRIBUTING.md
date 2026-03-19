# 🤝 Contributing to PyTorch Model Deployment Template

Thank you for your interest in contributing to our PyTorch Model Deployment Template! This document provides guidelines and instructions for contributing.

## 🎯 Code of Conduct

By participating in this project, you agree to abide by our Code of Conduct:
- Be respectful and inclusive
- Focus on constructive feedback
- Help others learn and grow
- Respect different perspectives and experiences

## 🚀 Getting Started

### **Prerequisites**
- Python 3.9+
- Docker and Docker Compose
- Git
- Basic understanding of PyTorch and FastAPI

### **Development Setup**
1. **Fork the repository**
   ```bash
   git clone https://github.com/aiops-templates/docker-pytorch.git
   cd docker-pytorch
   ```

2. **Set up virtual environment**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   pip install -r requirements.txt
   pip install -r requirements-dev.txt
   ```

3. **Set up development environment**
   ```bash
   # Start development services
   docker-compose up -d
   
   # Run tests
   pytest tests/ -v
   ```

## 📁 Project Structure

```
docker-pytorch/
├── app/                    # Application code
│   ├── main.py           # FastAPI application
│   ├── models/           # PyTorch model definitions
│   ├── api/              # API endpoints
│   ├── services/         # Business logic
│   └── utils/            # Helper functions
├── tests/                # Test suite
├── scripts/              # Utility scripts
├── config/               # Configuration files
├── kubernetes/           # Kubernetes manifests
├── monitoring/           # Monitoring configurations
└── docs/                 # Documentation
```

## 🎨 Development Workflow

### **1. Branch Naming**
Use descriptive branch names:
- `feature/add-gpu-support`
- `bugfix/fix-memory-leak`
- `docs/update-readme`
- `test/add-performance-tests`

### **2. Commit Messages**
Follow conventional commits:
```
feat: add GPU support for model inference
fix: resolve memory leak in batch processing
docs: update API documentation
test: add performance benchmarks
chore: update dependencies
```

### **3. Pull Request Process**
1. Create a feature branch from `main`
2. Make your changes with tests
3. Ensure all tests pass
4. Update documentation if needed
5. Create a pull request with description
6. Address review comments
7. Merge after approval

## 🧪 Testing

### **Running Tests**
```bash
# Run all tests
pytest tests/ -v

# Run specific test category
pytest tests/unit/ -v
pytest tests/integration/ -v

# Run with coverage
pytest --cov=app tests/ --cov-report=html

# Run in Docker
docker-compose run --rm app pytest tests/ -v
```

### **Test Requirements**
- New features require tests
- Bug fixes require regression tests
- Maintain 85%+ test coverage
- All tests must pass before merging

## 📝 Documentation

### **Updating Documentation**
1. **README.md**: Main documentation
2. **API Documentation**: Docstrings in code
3. **Examples**: Add usage examples
4. **Changelog**: Update for significant changes

### **Documentation Standards**
- Use clear, concise language
- Include code examples
- Document all public APIs
- Keep documentation up-to-date

## 🔧 Code Style

### **Python Style Guide**
We follow PEP 8 with some additions:

```python
# Good
def calculate_model_accuracy(predictions, labels):
    """Calculate accuracy of model predictions."""
    correct = sum(p == l for p, l in zip(predictions, labels))
    return correct / len(predictions)

# Bad
def calc_acc(preds,lbls):
    c=sum(p==l for p,l in zip(preds,lbls))
    return c/len(preds)
```

### **Formatting Tools**
```bash
# Auto-format code
black app/ tests/

# Sort imports
isort app/ tests/

# Check code style
flake8 app/ tests/

# Type checking
mypy app/
```

### **Type Hints**
Use type hints for all function signatures:

```python
from typing import List, Dict, Optional

def predict(
    inputs: List[Dict[str, float]],
    batch_size: int = 32
) -> List[Dict[str, float]]:
    """Make predictions on input data."""
    # Implementation
```

## 🐳 Docker Development

### **Local Development**
```bash
# Build and run
docker-compose up --build

# Run tests in Docker
docker-compose run --rm app pytest tests/ -v

# Access container shell
docker-compose exec app bash
```

### **Docker Best Practices**
- Keep image sizes small
- Use multi-stage builds
- Run as non-root user
- Include health checks
- Use .dockerignore

## 🔒 Security

### **Security Guidelines**
1. Never commit secrets or API keys
2. Validate all user input
3. Use environment variables for configuration
4. Keep dependencies updated
5. Run security scans regularly

### **Security Scanning**
```bash
# Scan for vulnerabilities
trivy image pytorch-model:latest

# Check for secrets
gitleaks --path . --verbose

# Dependency vulnerability check
safety check -r requirements.txt
```

## 🚀 Adding New Features

### **Feature Checklist**
- [ ] Tests for new functionality
- [ ] Documentation updates
- [ ] Backward compatibility considered
- [ ] Performance impact assessed
- [ ] Security implications reviewed

### **Example: Adding GPU Support**
1. Research GPU requirements
2. Update Dockerfile with GPU base
3. Add GPU detection logic
4. Update configuration
5. Add GPU-specific tests
6. Update documentation
7. Test on GPU hardware

## 🐛 Reporting Bugs

### **Bug Report Template**
```markdown
## Description
Brief description of the issue

## Steps to Reproduce
1. Step 1
2. Step 2
3. Step 3

## Expected Behavior
What should happen

## Actual Behavior
What actually happens

## Environment
- OS: [e.g., Ubuntu 22.04]
- Python Version: [e.g., 3.9.0]
- Docker Version: [e.g., 20.10.0]
- GPU: [e.g., NVIDIA RTX 3080]

## Additional Context
Screenshots, logs, etc.
```

## 💡 Feature Requests

### **Feature Request Template**
```markdown
## Problem Statement
Describe the problem this feature would solve

## Proposed Solution
Describe your proposed solution

## Alternatives Considered
Describe alternative solutions

## Additional Context
Any other context about the feature request
```

## 📈 Performance Contributions

### **Performance Guidelines**
1. Profile before optimizing
2. Focus on bottlenecks
3. Consider memory usage
4. Test with realistic data
5. Document performance improvements

### **Performance Testing**
```bash
# Run performance tests
pytest tests/performance/ -v

# Run benchmarks
python scripts/benchmark.py

# Profile code
python -m cProfile -o profile.stats app/main.py
```

## 🎭 Community Contributions

### **Ways to Contribute**
1. **Code**: Bug fixes, features, improvements
2. **Documentation**: Tutorials, examples, guides
3. **Testing**: Write tests, report bugs
4. **Support**: Help others in issues
5. **Ideas**: Feature suggestions, improvements

### **Getting Help**
- **GitHub Issues**: For bugs and feature requests
- **Discord**: Community discussions
- **Documentation**: Check docs first
- **Examples**: Look at existing code

## 📊 Quality Standards

### **Code Review Checklist**
- [ ] Code follows style guide
- [ ] Tests are included and pass
- [ ] Documentation is updated
- [ ] No security issues
- [ ] Performance considered
- [ ] Backward compatible

### **Release Checklist**
- [ ] All tests pass
- [ ] Documentation updated
- [ ] Changelog updated
- [ ] Version bumped
- [ ] Security scan clean
- [ ] Performance benchmarks pass

## 🏆 Recognition

Contributors will be recognized in:
- GitHub contributors list
- Release notes
- Documentation credits
- Community announcements

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

## 🙏 Thank You!

Thank you for contributing to making PyTorch model deployment easier for everyone!

---

**Last Updated:** March 18, 2026  
**Maintainer:** Kiro @ AI Operations  
**Contact:** contributions@aioperations.io