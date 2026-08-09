# devops-assignment

Minimal repo for an Ubuntu server setup script.

## Contents
- `setup-server.sh` — automated installer for Docker, Python, git, and basic tools on Ubuntu.

## Requirements
- Ubuntu (tested on Ubuntu releases)
- Internet access
- Run as root or with `sudo`

## Usage
Make the script executable and run it:

```bash
chmod +x setup-server.sh
sudo ./setup-server.sh
```

The script sets timezone to Asia/Jakarta, installs packages, configures the Docker repository, installs Docker Engine, enables the Docker service, and adds the original sudo user to the `docker` group (if applicable).

## Verification
After the script completes, verify installed software:

```bash
git --version
curl --version | head -1
zip -v | head -1 || true
python3 --version
python3 -m pip --version
docker --version
docker compose version
sudo systemctl is-active docker
```

If you ran the script as a non-root user, log out and log in again before using Docker without `sudo`.

## Notes
See `setup-server.sh` for the full implementation and comments.
