FROM node:24-bookworm-slim

WORKDIR /app
RUN chown node:node /app
COPY --chown=node:node frontend/package.json frontend/package-lock.json ./

USER node
RUN npm ci
COPY --chown=node:node frontend/ ./

CMD ["npm", "start", "--", "--host", "0.0.0.0", "--strictPort"]
