echo "Building KDC server Docker image..."
docker build -f Dockerfile -t kdc-server:latest .

echo "Applying Kubernetes configurations for KDC server..."
kubectl apply -f pvc.yml

echo "Starting KDC server in Kubernetes..."
kubectl apply -f service.yml

echo "Waiting for KDC server pod to be ready..."
kubectl apply -f statefulset.yml