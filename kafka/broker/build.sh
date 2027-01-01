# IMAGE_NAME=kafka-broker
# IMAGE_TAG=0.0.2
# IMAGE_FULLNAME=$IMAGE_NAME:$IMAGE_TAG
# echo "Building $IMAGE_FULLNAME Docker image..."
# docker build -f Dockerfile -q -t $IMAGE_FULLNAME .

echo "\nRun eval..."
eval $(minikube -p minikube docker-env)

echo "\nApply broker jaas config..."
kubectl delete secret kafka-jaas-broker-config -n kafka-dev
kubectl create secret generic kafka-jaas-broker-config --from-file=config/broker-jaas.conf -n kafka-dev

# echo "\nLoad image..."
# minikube image load docker.io/library/$IMAGE_FULLNAME

echo "\nStarting KDC server in Kubernetes..."
kubectl delete -f kafka-broker-service.yml
kubectl apply -f kafka-broker-service.yml

echo "\nWaiting for KDC server pod to be ready..."
kubectl delete -f kafka-broker-statefulset.yml
kubectl apply -f kafka-broker-statefulset.yml