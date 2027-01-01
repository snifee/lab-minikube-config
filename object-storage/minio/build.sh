# IMAGE_NAME=kdc-server-1
# IMAGE_TAG=0.8.11
# IMAGE_FULLNAME=$IMAGE_NAME:$IMAGE_TAG

# echo "Building KDC server Docker image $IMAGE_FULLNAME..."
# docker build -f Dockerfile -q -t $IMAGE_FULLNAME .

# echo "\nRun eval..."
# eval $(minikube -p minikube docker-env)

# echo "\nLoad image..."
# minikube image load minio/minio:latest

echo "\nApplying Minio PV..."
kubectl apply -f minio-pv.yaml

echo "\nApplying Minio PVC..."
kubectl apply -f minio-pvc.yaml

echo "\nApplying Minio Service..."
kubectl delete -f minio-service.yaml
kubectl apply -f minio-service.yaml

echo "\nApply for Minio Statefulset to be ready..."
kubectl delete -f minio-statefulset.yaml
kubectl apply -f minio-statefulset.yaml