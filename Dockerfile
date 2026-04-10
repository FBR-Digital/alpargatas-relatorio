# ─────────────────────────────────────────────────────────────
# FBR Digital — Dashboard Alpargatas
# Imagem: nginx alpine (~25 MB) servindo HTML estático
# Deploy: Google Cloud Run
# ─────────────────────────────────────────────────────────────

FROM nginx:1.27-alpine

# Remove a config padrão do nginx
RUN rm /etc/nginx/conf.d/default.conf

# Copia nossa config customizada
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copia o dashboard para o diretório público do nginx
COPY fbr_alpargatas_dashboard.html /usr/share/nginx/html/index.html

# Cloud Run injeta a porta via variável PORT (padrão 8080)
EXPOSE 8080

# Healthcheck — Cloud Run usa isso para validar que o container subiu
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://localhost:8080/ | grep -q "FBR" || exit 1

# nginx já tem seu próprio entrypoint — só garantimos que rode em foreground
CMD ["nginx", "-g", "daemon off;"]
