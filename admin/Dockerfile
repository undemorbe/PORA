# Build stage
FROM node:22-alpine AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build


# Runtime stage
FROM nginx:1.27-alpine

# Подставляется только ADMIN_PATH, переменные nginx остаются как есть
ENV NGINX_ENVSUBST_FILTER=^ADMIN_PATH$
COPY nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
