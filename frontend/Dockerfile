# Stage 1: (placeholder) build
FROM node:18-alpine AS build
WORKDIR /app
COPY package.json ./
RUN npm ci --ignore-scripts || npm install
COPY public/ public/
RUN npm run build

# Stage 2: serve with NGINX
FROM nginx:alpine
COPY --from=build /app/build /usr/share/nginx/html
# SPA handling
RUN printf 'server {\n  listen 80;\n  root /usr/share/nginx/html;\n  index index.html;\n  location / { try_files $uri /index.html; }\n  location /api/ { proxy_pass http://backend-svc.app.svc.cluster.local:5000/; }\n}\n' > /etc/nginx/conf.d/default.conf
EXPOSE 80
