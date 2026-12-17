<<<<<<< HEAD
# linuxops-project
=======
# LinuxOps – Server Monitoring & GitOps Deployment

A learning project combining Bash-based Linux telemetry, a Flask dashboard, Docker, GitHub Actions, Kubernetes and Argo CD.

## Local run (Ubuntu/Linux)
```bash
sudo apt update
sudo apt install -y python3 python3-venv git
git clone https://github.com/Saurabhdhande12/linuxops-project.git
cd linuxops-project
chmod +x monitor.sh entrypoint.sh scripts/local-run.sh
./scripts/local-run.sh
```
Open http://localhost:8080. The local runner starts the Bash metrics collector in the background and Flask in the foreground. Stop both with Ctrl+C.

## Docker
```bash
docker compose up --build -d
docker compose logs -f
```
Open http://localhost:8080.

## Kubernetes + Argo CD
Prerequisites: Docker, kubectl, kind, and Argo CD CLI or access to its UI.
```bash
kind create cluster --name linuxops
kubectl apply -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=Available deployment/argocd-server -n argocd --timeout=300s
```
Update `k8s/deployment.yaml` and `argocd/application.yaml` with your GitHub username and repository URL. For a public GHCR package, ensure package visibility is public; for private packages, configure an imagePullSecret in Kubernetes.
```bash
kubectl apply -f argocd/application.yaml
kubectl port-forward svc/linuxops -n linuxops 8080:80
```
The Argo CD application watches the `k8s/` directory on the `main` branch.

## CI/CD setup
1. Create a GitHub repository named `linuxops` and push this project to its `main` branch.
2. Replace `YOUR_GITHUB_USERNAME` in the two manifests.
3. In GitHub, enable Actions and allow GitHub Actions to read/write repository contents (Settings → Actions → General → Workflow permissions).
4. Make a normal code change and push to `main`. The workflow validates Python and Bash, builds and pushes an image tagged with the commit SHA, then updates the Kubernetes manifest. Argo CD detects that Git change and deploys it.
5. In GitHub Packages, set the container package visibility to public for the simplest learning setup.

## Notes
- The container reports metrics for its own container environment, not the physical Linux host. For host-level monitoring, run a host agent and securely expose its metrics rather than mounting the host filesystem or Docker socket into the app.
- The service checks are best-effort and may be unavailable in containers without systemd.
- This is a lab project. Do not expose the dashboard publicly without authentication, TLS, and access controls.
>>>>>>> 7193a9e (Initial LinuxOps project setup)
