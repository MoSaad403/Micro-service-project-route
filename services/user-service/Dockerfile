FROM node:22-alpine

WORKDIR /app

COPY services/user-service/package*.json ./

RUN npm ci --omit=dev

COPY services/user-service/src ./src

ENV NODE_ENV=production
ENV PORT=3001

COPY --chmod=755 scripts/with-secrets.sh ./with-secrets.sh
USER node

EXPOSE 3001

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:3001/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

ENTRYPOINT ["./with-secrets.sh", "user-service"]
CMD ["npm", "start"]
