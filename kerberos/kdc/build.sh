IMAGE_NAME=kdc-server-1
IMAGE_TAG=0.8.17
IMAGE_FULLNAME=$IMAGE_NAME:$IMAGE_TAG

echo "Building KDC server Docker image $IMAGE_FULLNAME..."
docker build -f Dockerfile -q -t $IMAGE_FULLNAME .

echo "\nRun eval..."
eval $(minikube -p minikube docker-env)

echo "\nLoad image..."
minikube image load docker.io/library/$IMAGE_FULLNAME

echo "\nApplying Kubernetes PV for KDC server..."
kubectl apply -f kerberos-storage-pv.yml

echo "\nApplying Kubernetes PVC for KDC server..."
kubectl apply -f kerberos-storage-pvc.yml

echo "\nApplying KDC service yml in Kubernetes..."
kubectl apply -f kdc-service.yml

echo "\nApply for KDC deployment to be ready..."
kubectl delete -f kdc-statefulset.yml
kubectl apply -f kdc-statefulset.yml