FROM python:3.11-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .

ARG VERSION=2.0
RUN echo "$VERSION" > /app/VERSION

ENV APP_PORT=5002
ENV PYTHONDONTWRITEBYTECODE=1
EXPOSE 5002
CMD ["python", "app.py"]
