#!/usr/bin/env bash

set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

log() {
    printf '\n[setup] %s\n' "$*"
}

# Use sudo only when not running as root
if [[ "${EUID}" -ne 0 ]]; then
    SUDO="sudo"
else
    SUDO=""
fi

# Validate operating system first
if [[ ! -f /etc/os-release ]]; then
    echo "Unable to detect operating system."
    exit 1
fi

. /etc/os-release

if [[ "${ID}" != "ubuntu" ]]; then
    echo "This script supports Ubuntu only."
    exit 1
fi

log "Detected Ubuntu ${VERSION_ID}"

log "Set timezone to Asia/Jakarta"
$SUDO timedatectl set-timezone Asia/Jakarta

log "Update and upgrade packages"
$SUDO apt-get update
$SUDO apt-get upgrade -y

log "Install base tools"
$SUDO apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    git \
    zip \
    unzip \
    python3 \
    python3-pip

log "Configure Docker repository"

$SUDO install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
    | $SUDO gpg --dearmor --yes \
    -o /etc/apt/keyrings/docker.gpg

$SUDO chmod a+r /etc/apt/keyrings/docker.gpg

ARCH="$(dpkg --print-architecture)"

echo \
    "deb [arch=${ARCH} signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" \
    | $SUDO tee /etc/apt/sources.list.d/docker.list > /dev/null

log "Install Docker Engine"

$SUDO apt-get update

$SUDO apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

log "Enable and start Docker"
$SUDO systemctl enable --now docker

# Add original sudo user to Docker group
if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
    log "Add ${SUDO_USER} to docker group"
    $SUDO usermod -aG docker "${SUDO_USER}"
fi

log "Verification"

printf '\nTimezone:\n'
timedatectl | grep "Time zone" || true

printf '\nInstalled versions:\n'
git --version
curl --version | head -1
zip -v | head -1 || true
python3 --version
python3 -m pip --version
docker --version
docker compose version

printf '\nDocker service:\n'
$SUDO systemctl is-active docker

log "Setup completed successfully."

if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
    echo "Please log out and log in again before using Docker without sudo."
fi