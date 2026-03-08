# ═══════════════════════════════════════════════════════════════
# Stage 1 – Dependency cache
# node_modules cached separately from source — only invalidated
# when package-lock.json changes, not on every code change.
# ═══════════════════════════════════════════════════════════════
FROM node:20-alpine AS deps

WORKDIR /app

COPY package.json package-lock.json* ./

RUN npm ci --frozen-lockfile --prefer-offline

# ═══════════════════════════════════════════════════════════════
# Stage 2 – Build
# ═══════════════════════════════════════════════════════════════
FROM node:20-alpine AS builder

ARG BUILD_DATE
ARG GIT_COMMIT
ARG VITE_API_URL=/api

WORKDIR /app

# Copy deps from previous stage
COPY --from=deps /app/node_modules ./node_modules

# Copy source
COPY . .

# Set build-time env vars for Vite
ENV VITE_API_URL=${VITE_API_URL}
ENV NODE_ENV=production

RUN npm run build

# ═══════════════════════════════════════════════════════════════
# Stage 3 – Nginx runtime (tiny final image)
# ═══════════════════════════════════════════════════════════════
FROM nginx:1.25-alpine AS runtime

ARG BUILD_DATE
ARG GIT_COMMIT

LABEL org.opencontainers.image.title="SaaS Billing Platform - Frontend" \
      org.opencontainers.image.description="React 18 + TypeScript + TailwindCSS SPA" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.revision="${GIT_COMMIT}" \
      org.opencontainers.image.source="https://github.com/your-org/saas-billing-platform" \
      org.opencontainers.image.licenses="MIT"

# Remove default nginx page
RUN rm -rf /usr/share/nginx/html/*

# Copy built SPA assets
COPY --from=builder /app/dist /usr/share/nginx/html

# Custom nginx config for SPA routing + security headers
COPY nginx.conf /etc/nginx/conf.d/default.conf

# nginx runs as non-root (nginx user exists in the base image)
RUN chown -R nginx:nginx /usr/share/nginx/html && \
    chown -R nginx:nginx /var/cache/nginx && \
    chown -R nginx:nginx /var/log/nginx && \
    touch /var/run/nginx.pid && \
    chown nginx:nginx /var/run/nginx.pid

USER nginx

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["nginx", "-g", "daemon off;"]
