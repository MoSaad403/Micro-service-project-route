
FROM node:22-alpine
RUN apk upgrade --no-cache busybox

WORKDIR /app

# Install production dependencies
COPY services/gateway/package*.json ./
RUN npm ci --omit=dev && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx

# Copy Gateway source code
COPY services/gateway/src ./src

# Copy Frontend
COPY frontend ./frontend

# Runtime configuration
ENV NODE_ENV=production
ENV PORT=8080
ENV FRONTEND_DIR=/app/frontend

# Run as non-root
COPY --chmod=755 scripts/with-secrets.sh ./with-secrets.sh
# Normalize line endings for Linux execution.
RUN sed -i 's/\r$//' ./with-secrets.sh
USER node

EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:8080/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

ENTRYPOINT ["/bin/sh", "./with-secrets.sh", "gateway"]
CMD ["node", "src/index.js"]
