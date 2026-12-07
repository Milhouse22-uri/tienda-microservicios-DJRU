#!/usr/bin/env bash
# SOLO si tu cluster NO publica los LoadBalancer en localhost (kind, minikube...).
# Abre port-forward de todos los servicios. Ctrl+C para cerrarlos.
set -euo pipefail
trap 'kill 0' EXIT
for par in api-usuarios:8001:8001 api-productos:8002:8002 api-envios:8003:8003 \
           api-inventario:8004:8004 api-carrito:8005:8005 api-pedidos:8006:8006 \
           api-pagos:8007:8007 api-resenas:8008:8008 frontend-tienda:4200:4200; do
  IFS=: read -r nombre local remoto <<< "$par"
  kubectl port-forward -n tienda "svc/$nombre" "$local:$remoto" &
done
echo "Tienda: http://localhost:4200"
wait
