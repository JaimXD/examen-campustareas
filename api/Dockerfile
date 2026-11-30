FROM node:24-alpine

WORKDIR /app
ENV NODE_ENV=production

# 1) Primero solo los manifiestos: así la capa de dependencias se cachea
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# 2) Después el código
COPY --chown=node:node . .

# 3) Sin privilegios de root
USER node

EXPOSE 3000
CMD ["node", "src/server.js"]