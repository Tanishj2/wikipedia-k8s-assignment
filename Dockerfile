# Main Dockerfile for Docker-in-Docker with k3d
# This container runs the entire Kubernetes cluster within Docker

FROM docker:27-dind

# Enable cgroup v2 compatibility
ENV DOCKER_OPTS="--exec-opt native.cgroupdriver=cgroupfs"

# Install system dependencies
RUN apk add --no-cache \
    bash \
    curl \
    wget \
    git \
    nano \
    vim \
    jq \
    tar \
    gzip \
    ca-certificates \
    openssl

# Install kubectl
RUN curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" && \
    chmod +x kubectl && \
    mv kubectl /usr/local/bin/kubectl

# Install Helm
RUN curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Install KIND (Kubernetes in Docker - better for Docker-in-Docker)
RUN curl -Lo ./kind "https://kind.sigs.k8s.io/dl/v0.24.0/kind-linux-amd64" && \
    chmod +x ./kind && \
    mv ./kind /usr/local/bin/kind

# Set working directory
WORKDIR /workspace

# Copy project files
COPY wiki-service /workspace/wiki-service
COPY wiki-chart /workspace/wiki-chart
COPY kind-config.yaml /workspace/kind-config.yaml
COPY start-cluster.sh /workspace/start-cluster.sh
COPY deploy.sh /workspace/deploy.sh

# Make scripts executable
RUN chmod +x /workspace/start-cluster.sh /workspace/deploy.sh

# Expose port 8080 for accessing services
EXPOSE 8080

# Set entrypoint
ENTRYPOINT ["/bin/bash"]
CMD ["/workspace/start-cluster.sh"]

