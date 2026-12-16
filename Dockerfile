# ==============================================================================
# STAGE 1: Build Flutter Web Application
# ==============================================================================
# Image dựng sẵn ghcr.io/cirruslabs/flutter chỉ có tới Flutter 3.44 (Dart 3.12),
# còn pubspec cần Dart >= 3.13.4: tự cài Flutter stable 3.50.3 (Dart 3.14).
FROM debian:bookworm-slim AS builder

ARG FLUTTER_VERSION=3.50.3
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
    | tar -xJ -C /opt \
    && git config --global --add safe.directory /opt/flutter
ENV PATH="/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:${PATH}"
RUN flutter config --no-analytics --enable-web && flutter precache --web

WORKDIR /app

# Cache dependencies
COPY pubspec.yaml pubspec.lock* ./
RUN flutter pub get

# Copy application source code
COPY . .

# Build web release
RUN flutter build web --release

# ==============================================================================
# STAGE 2: Lightweight Production Web Server (Alpine Nginx ~25MB)
# ==============================================================================
FROM nginx:alpine

# Clean default nginx website
RUN rm -rf /usr/share/nginx/html/*

# Copy compiled Flutter Web bundle from Stage 1
COPY --from=builder /app/build/web /usr/share/nginx/html

# Copy optimized Nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 8080 (standard for cloud services)
EXPOSE 8080

# Dynamically listen on $PORT if provided by Railway / Render, fallback to 8080
CMD ["/bin/sh", "-c", "sed -i 's/listen 8080;/listen '\"${PORT:-8080}\"';/g' /etc/nginx/conf.d/default.conf && exec nginx -g 'daemon off;'"]
