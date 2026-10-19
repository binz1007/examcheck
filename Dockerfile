# ==============================================================================
# STAGE 1: Build Flutter Web Application
# ==============================================================================
FROM ghcr.io/cirruslabs/flutter:stable AS builder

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
