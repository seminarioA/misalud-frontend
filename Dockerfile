# ============================
# ETAPA 1: Build del frontend
# ============================
FROM node:22.20.0 AS build

# Establecer directorio de trabajo
WORKDIR /app

# Copiar package.json y package-lock.json
COPY package*.json ./

# Instalar dependencias
RUN npm ci

# Copiar el resto del código
COPY . .

# Compilar la aplicación Angular (modo producción + SSR)
RUN npm run build

# ============================
# ETAPA 2: Servidor de producción (SSR con Express)
# ============================
FROM node:22.20.0 AS runtime

# Crear usuario no-root por seguridad
RUN useradd --create-home --shell /bin/bash appuser

WORKDIR /app

# Copiar los artefactos compilados desde la etapa anterior
COPY --from=build /app/dist ./dist
COPY package*.json ./

# Instalar solo dependencias necesarias para producción
RUN npm ci --omit=dev

# Establecer variables de entorno
ENV NODE_ENV=production
ENV PORT=4000

# Exponer el puerto
EXPOSE 4000

# Cambiar al usuario no-root
USER appuser

# Comando de inicio del servidor SSR
CMD ["node", "dist/misalud-frontend/server/server.mjs"]
