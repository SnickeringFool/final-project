# Final Project: Spring Boot, MySQL, Jenkins and Nexus on Minikube

## Setup tools
Docker, Minikube and kubectl on Ubuntu:

```bash
sudo apt update
sudo apt install -y git curl unzip docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker $USER   # log out and back in afterwards
curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
sudo snap install kubectl --classic
minikube start --driver=docker --cpus=4 --memory=6g
```

## Run everything
```bash
chmod +x deploy.sh
./deploy.sh
```
The script starts Minikube if needed, builds the webapp image, applies every YAML file in `k8s/`, waits for the rollouts and prints a final check.

## Images
- mysql:8.4
- jenkins/jenkins:lts-jdk21
- sonatype/nexus3:latest
- demo-webapp:1.0 (built locally with `minikube image build`)

## Access (port-forward)
- Webapp: `kubectl port-forward service/webapp 8080:8080` then http://localhost:8080/ and http://localhost:8080/db
- Jenkins: `kubectl port-forward service/jenkins 8083:8080` then http://localhost:8083
- Nexus: `kubectl port-forward service/nexus 8081:8081` then http://localhost:8081

## Kubernetes files
| File | Apply | Verify |
|---|---|---|
| k8s/mysql-configmap.yaml | `kubectl apply -f k8s/mysql-configmap.yaml` | `kubectl get configmap mysql-config` |
| k8s/pv.yaml | `kubectl apply -f k8s/pv.yaml` | `kubectl get pv` |
| k8s/pvc.yaml | `kubectl apply -f k8s/pvc.yaml` | `kubectl get pvc` |
| k8s/mysql-deployment.yaml | `kubectl apply -f k8s/mysql-deployment.yaml` | `kubectl get pods -l app=mysql` |
| k8s/service.yaml | `kubectl apply -f k8s/service.yaml` | `kubectl get services` |
| k8s/webapp-deployment.yaml | `kubectl apply -f k8s/webapp-deployment.yaml` | `kubectl get pods -l app=webapp` |
| k8s/jenkins-deployment.yaml | `kubectl apply -f k8s/jenkins-deployment.yaml` | `kubectl get pods -l app=jenkins` |
| k8s/nexus-deployment.yaml | `kubectl apply -f k8s/nexus-deployment.yaml` | `kubectl get pods -l app=nexus` |

## CI
The `Jenkinsfile` checks out the code, builds the JAR with `./mvnw clean package` and deploys it to the Nexus `maven-snapshots` repository using the Jenkins credential `nexus-credentials`.


