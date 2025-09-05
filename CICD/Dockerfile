FROM python:3.11-slim

WORKDIR /app

# Install deps early (cached layer)
COPY app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy source code
COPY app ./app

# Use $PORT for Azure compatibility
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port $PORT"]
