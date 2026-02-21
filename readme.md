# Minilab Kubernetes - Minikube

## Namespaces

In this minikube cluster consist several namespases

- `kafka-dev`
- `kerberos-dev`

## Cheetsheet

- `minikube start` to start minikube cluster
- `minikube stop` to stop minikube cluster
- `minikube addons enable registry` to enable registry addons on local minikube cluster
- `minikube start --vm-driver="virtualbox" --insecure-registry="$REG_IP":80`
- `eval $(minikube -p minikube docker-env)`

## KDC & SSH Server

A container running both a KDC and SSH server. KDC default ports are exposed, localhost port `2222` is mapped to the SSH server port. The container's KDC instance is identical to the `kdc-server` in this project.

## Kafka Broker

- `kubectl port-forward svc/kafka-broker-service 9092:9092 -n kafka-dev`
-

## Refrence

- <https://github.com/khiemdoan/kafka-kraft-cluster-docker-compose/blob/main/compose.yaml> 

---
***Author: Arfal***
