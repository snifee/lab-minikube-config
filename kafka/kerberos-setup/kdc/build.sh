IMAGE_NAME=kdc-server-1
IMAGE_TAG=0.5.15
IMAGE_FULLNAME=$IMAGE_NAME:$IMAGE_TAG

echo "Building KDC server Docker image..."
docker build -f Dockerfile -q -t $IMAGE_FULLNAME .

echo "\nRun eval..."
eval $(minikube -p minikube docker-env)

echo "\nLoad image..."
minikube image load docker.io/library/$IMAGE_FULLNAME

echo "\nApplying Kubernetes PV for KDC server..."
kubectl apply -f kerberos-storage-pv.yml

echo "\nApplying Kubernetes PVC for KDC server..."
kubectl apply -f kerberos-storage-pvc.yml

echo "\nStarting KDC server in Kubernetes..."
kubectl apply -f service.yml

echo "\nWaiting for KDC server pod to be ready..."
kubectl apply -f deployment.yml