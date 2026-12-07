#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

SERVICIOS="api-usuarios api-productos api-envios api-inventario api-carrito api-pedidos api-pagos api-resenas frontend-tienda"

echo "==> Contexto de Kubernetes: $(kubectl config current-context)"
kubectl get nodes

echo "==> Deteniendo Docker Compose para liberar los puertos (no borra datos)"
docker compose stop || true

echo "==> Construyendo imagenes"
for s in $SERVICIOS; do
  docker build -t "$s:1.0" "./$s"
done

echo "==> Creando namespace"
kubectl apply -f k8s/00-namespace.yaml

echo "==> Cargando scripts SQL (db/init) como ConfigMap"
kubectl create configmap db-init --from-file=db/init -n tienda --dry-run=client -o yaml | kubectl apply -f -

echo "==> Aplicando manifiestos"
kubectl apply -f k8s/

echo "==> Esperando a que todo este listo (puede tardar unos minutos)"
kubectl wait --for=condition=available deployment --all -n tienda --timeout=600s

kubectl get pods -n tienda
echo
echo "Listo. Tienda: http://localhost:4200"
