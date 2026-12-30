FROM node:22-alpine
RUN apk upgrade --no-cache busybox

WORKDIR /app

COPY services/notification-service/package*.json ./

RUN npm ci --omit=dev && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx

COPY services/notification-service/src ./src

ENV NODE_ENV=production
ENV PORT=3004

COPY --chmod=755 scripts/with-secrets.sh ./with-secrets.sh
# Normalize line endings for Linux execution.
RUN sed -i 's/\r$//' ./with-secrets.sh
USER node

EXPOSE 3004

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:3004/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

ENTRYPOINT ["/bin/sh", "./with-secrets.sh", "notification-service"]
CMD ["node", "src/index.js"]
