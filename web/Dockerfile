# Build stage
FROM node:22-alpine AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
ARG VITE_YANDEX_METRIKA_ID="115977721"
ARG VITE_YANDEX_METRIKA_WEBVISOR="true"
ENV VITE_YANDEX_METRIKA_ID=$VITE_YANDEX_METRIKA_ID
ENV VITE_YANDEX_METRIKA_WEBVISOR=$VITE_YANDEX_METRIKA_WEBVISOR
RUN npm run build


# Runtime stage
FROM nginx:1.27-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
