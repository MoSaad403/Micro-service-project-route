# Microshop DevOps Documentation

## Architecture
Five Node.js services: Gateway, User, Product, Order and Notification. PostgreSQL stores application data in four databases. Redis provides caching, rate limiting, token revocation, idempotency and event streaming.

Only Gateway is exposed to users. Internal services, PostgreSQL and Redis use internal networking.

## Docker Compose
Generate local secrets with ./scripts/generate-secrets.sh.
Start with docker compose up -d --build.
Open http://localhost:8080.
Verify using docker compose ps and curl http://localhost:8080/api/health.
Run integration tests with ./scripts/test.sh.

## Kubernetes

The application runs in the `microshop` namespace.

Apply resources in this order:
1. `kubectl apply -f k8s/01-security.yaml`
2. Create the `microshop-secrets` Kubernetes Secret using the locally generated secret files.
3. `kubectl apply -f k8s/00-data.yaml`
4. `kubectl apply -f k8s/10-apps.yaml`
5. `kubectl apply -f k8s/20-network-policies.yaml`

Check workloads with `kubectl get pods -n microshop`.
Access the Gateway with `kubectl port-forward -n microshop svc/gateway 8081:8080`.
Verify using `curl http://localhost:8081/api/health`.

### Deploy images from GHCR

Log in to GHCR and create the `ghcr-secret` image pull secret in the `microshop` namespace using a token with `read:packages` permission. Do not commit the token.

Use the full Git commit SHA tag published by CI for all five application images. Configure the deployments to use `ghcr-secret` as an imagePullSecret, then update the five deployment image references to their matching `ghcr.io/<owner>/microshop-<service>:<commit-sha>` image and wait for each rollout to complete.


## Secrets
Secrets are generated locally and mounted read-only under /run/secrets.
Never commit .secrets, passwords, tokens or kubeconfig files.
Production should use a managed secret solution such as Vault, Sealed Secrets or External Secrets Operator.

## Private Registry
GHCR is the target private registry. Images must use Git commit SHA tags. Kubernetes requires an imagePullSecret with permission to pull private packages.

## CI/CD
The workflow is .github/workflows/ci.yml.
It runs on pushes, pull requests and manual dispatch.
Stages include Compose build, health verification, integration tests, Hadolint, Trivy, Kubeconform and GHCR publishing after successful checks.
Pull requests do not publish images. Local Minikube deployment requires a reachable cluster and secured credentials.

## Security
Application containers use non-root execution. Kubernetes configures probes, resource limits, read-only root filesystems, dropped capabilities and disabled privilege escalation.
Security tools include Gitleaks, Trivy, Hadolint, CodeQL, Kubeconform and Dependabot.
NetworkPolicy enforcement depends on CNI support and must be verified.

## Docker Compose vs Kubernetes

| Comparison Area | Docker Compose | Kubernetes |
|---|---|---|
| Main Purpose | Runs and manages containers on a single Docker host. | Orchestrates and manages containerized applications across a cluster. |
| Deployment | Uses a docker-compose.yml file. | Uses Kubernetes YAML manifests, Kustomize, or Helm. |
| Networking | Provides container networking and service-name DNS resolution. | Provides cluster networking and Service-based discovery. |
| External Access | Publishes the Gateway port to the host. Internal services remain private. | Exposes the Gateway through Ingress or port-forward. Internal services use ClusterIP. |
| Scaling | Supports manual service scaling. | Supports declarative replica management and automatic reconciliation. |
| Health Checks | Uses Docker healthchecks. | Uses readiness and liveness probes. |
| Recovery | Restart policies restart failed containers. | Controllers recreate failed Pods and maintain the desired replica count. |
| Resource Management | Supports container resource limits. | Supports CPU and memory requests and limits. |
| Secrets Management | Uses Docker Secrets to provide sensitive values to containers. | Uses Kubernetes Secrets mounted into Pods. |
| Persistent Storage | Uses Docker volumes for persistent data. | Uses PersistentVolumeClaims and PersistentVolumes. |
| Security | Supports non-root users, read-only filesystems, dropped capabilities, and security options. | Supports Pod Security Contexts, NetworkPolicies, non-root execution, and restricted capabilities. |
| Image Registry | Images can be built locally or pulled from a registry. | Images are pulled from a registry using imagePullSecrets when authentication is required. |
| Best Use Case | Local development and running the complete application on one host. | Production-style orchestration, scaling, service recovery, and cluster management. |

Both approaches run the same Microshop application. Docker Compose provides a simpler way to run the system locally, while Kubernetes provides orchestration, replica management, and stronger cluster-level control.

## Submission Evidence
Capture healthy Docker Compose containers, passing integration tests, ready Kubernetes Pods, HTTP 200 health response, successful GitHub Actions, GHCR SHA-tagged images and security scan results.
