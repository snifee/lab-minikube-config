echo "Building KDC server Docker image..."
docker build -f Dockerfile -q -t kdc-server-1:latest .

echo "\nApplying Kubernetes configurations for KDC server..."
kubectl apply -f pvc.yml

echo "\nStarting KDC server in Kubernetes..."
kubectl apply -f service.yml

echo "\nWaiting for KDC server pod to be ready..."
kubectl apply -f deployment.yml