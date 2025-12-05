# Use official Python runtime as base image
FROM python:3.11-slim

# Set working directory in container
WORKDIR /code

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install UV for faster package installation
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV UV_SYSTEM_PYTHON=1
# IMPORTANT: Add /code to Python path
ENV PYTHONPATH=/code

# Copy dependency files
COPY pyproject.toml ./

# Install dependencies using UV
RUN uv pip install --no-cache -r pyproject.toml

# Copy application code
COPY ./app ./app

# Expose port
EXPOSE 8000

# Run the application
# Use python -m to ensure proper module resolution
CMD ["python", "-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]