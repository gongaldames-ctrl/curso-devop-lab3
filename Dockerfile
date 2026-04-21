# Stage 1: Build - Aquí compilamos la aplicación
FROM node:24-alpine AS builder

WORKDIR /app

# Copiar archivos de configuración
COPY package*.json ./
COPY nest-cli.json ./
COPY tsconfig*.json ./

# Instalar dependencias incluyendo devDependencies para compilar
RUN npm ci

# Copiar código fuente
COPY src/ ./src/

# Compilar la aplicación
RUN npm run build

# Stage 2: Producción - Imagen liviana final
FROM node:24-alpine

WORKDIR /app

# Crear usuario no-root por seguridad
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

# Copiar solo lo necesario desde el stage builder
COPY --from=builder --chown=nodejs:nodejs /app/dist ./dist
COPY --from=builder --chown=nodejs:nodejs /app/package*.json ./

# Instalar SOLO dependencias de producción
RUN npm install --only=production && \
    npm cache clean --force

# Cambiar a usuario no-root
USER nodejs

EXPOSE 3000

# Comando para ejecutar la aplicación
CMD ["node", "dist/main.js"]# Stage 1: Build - Aquí compilamos la aplicación
FROM node:24-alpine AS builder

WORKDIR /app

# Copiar archivos de configuración
COPY package*.json ./
COPY nest-cli.json ./
COPY tsconfig*.json ./

# Instalar dependencias incluyendo devDependencies para compilar
RUN npm ci

# Copiar código fuente
COPY src/ ./src/

# Compilar la aplicación
RUN npm run build

# Stage 2: Producción - Imagen liviana final
FROM node:24-alpine

WORKDIR /app

# Crear usuario no-root por seguridad
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

# Copiar solo lo necesario desde el stage builder
COPY --from=builder --chown=nodejs:nodejs /app/dist ./dist
COPY --from=builder --chown=nodejs:nodejs /app/package*.json ./

# Instalar SOLO dependencias de producción
RUN npm install --only=production && \
    npm cache clean --force

# Cambiar a usuario no-root
USER nodejs

EXPOSE 3000

# Comando para ejecutar la aplicación
CMD ["node", "dist/main.js"]
