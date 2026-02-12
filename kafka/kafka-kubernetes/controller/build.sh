# IMAGE_NAME=kafka-controller
# IMAGE_TAG=0.2.9
# IMAGE_FULLNAME=$IMAGE_NAME:$IMAGE_TAG
# echo "Building $IMAGE_FULLNAME Docker image..."
# docker build -f Dockerfile -q -t $IMAGE_FULLNAME .

# echo "\nRun eval..."
# eval $(minikube -p minikube docker-env)

# echo "\nLoad image..."
# minikube image load docker.io/library/$IMAGE_FULLNAME

echo "\nApply controller jaas config..."
kubectl delete secret kafka-jaas-controller-config -n kafka-dev
kubectl create secret generic kafka-jaas-controller-config --from-file=config/controller-jaas.conf -n kafka-dev

# echo "\nApply controller jaas config..."
# kubectl create secret generic kafka-controller-keytab --from-file=config/kafka-controller.keytab -n kafka-dev

echo "\nStarting KDC server in Kubernetes..."
kubectl apply -f kafka-controller-service.yml

echo "\nWaiting for KDC server pod to be ready..."
kubectl apply -f kafka-controller-deployment.yml