FROM node:22-alpine AS builder

WORKDIR /app

COPY package.json package-lock.json* ./
RUN npm ci

COPY . .
RUN npm run build

FROM node:22-alpine

RUN addgroup -g 1001 -S nuxt && adduser -S nuxt -G nuxt -u 1001

WORKDIR /app

COPY --from=builder /app/.output ./.output

USER nuxt

ENV NODE_ENV=production
ENV API_BASE_URL=http://backend-symfony-api:80/api/v1

EXPOSE 3001

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:3001/ || exit 1

CMD ["node", ".output/server/index.mjs"]
