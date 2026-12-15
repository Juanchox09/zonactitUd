# Compila el frontend apuntando a /api y lo sirve con Caddy (https automático).
FROM node:22-slim AS compilar
WORKDIR /app
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
RUN VITE_API_URL=/api npm run build

FROM caddy:2-alpine
COPY deploy/Caddyfile /etc/caddy/Caddyfile
COPY --from=compilar /app/dist /srv
