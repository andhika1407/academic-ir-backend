FROM python:3.11-slim

WORKDIR /app

# Install system dependencies (needed by some Python packages like PyMuPDF/lxml)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Pre-download common NLTK data (safe to keep even if already downloaded at runtime)
RUN python -c "import nltk; nltk.download('punkt', quiet=True); nltk.download('punkt_tab', quiet=True); nltk.download('stopwords', quiet=True)"

# Copy backend source and data
COPY . .

# Hugging Face Spaces uses port 7860 by default
EXPOSE 7860

CMD ["uvicorn", "app.api:app", "--host", "0.0.0.0", "--port", "7860"]
