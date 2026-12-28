#!/usr/bin/env bash

set -Eeuo pipefail

# Configuration
DOCKER_DIR="/srv/docker"
AUTO_REBOOT=1

# Logging
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

# Require root privileges
if [[ "$EUID" -ne 0 ]]; then
    log "ERROR: This script must run as root."
    exit 1
fi

# Prevent overlapping update runs
exec 9>/run/lock/server-update.lock

if ! flock -n 9; then
    log "Another update process is already running. Exiting."
    exit 0
fi

# Verify Docker is running
if ! systemctl is-active --quiet docker; then
    log "ERROR: Docker daemon is not running."
    exit 1
fi

# Update Fedora
log "Starting Fedora package updates."

dnf upgrade --refresh -y

log "Fedora package updates completed."

# Discover and update Docker Compose projects
log "Discovering Docker Compose projects in $DOCKER_DIR"

PROJECT_COUNT=0

while IFS= read -r -d '' PROJECT_DIR; do

    if [[ -f "$PROJECT_DIR/compose.yaml" ||
          -f "$PROJECT_DIR/compose.yml" ||
          -f "$PROJECT_DIR/docker-compose.yaml" ||
          -f "$PROJECT_DIR/docker-compose.yml" ]]; then

        PROJECT_NAME="${PROJECT_DIR##*/}"

        log "Updating Docker project: $PROJECT_NAME"

        cd "$PROJECT_DIR"

        docker compose pull
        docker compose up -d

        log "Completed Docker project: $PROJECT_NAME"

        ((PROJECT_COUNT += 1))

    fi

done < <(find "$DOCKER_DIR" -mindepth 1 -maxdepth 1 -type d -print0)

log "Docker Compose update process completed."
log "Updated $PROJECT_COUNT Compose projects."

# Check whether Fedora recommends a reboot
log "Checking whether a system reboot is required."

set +e
dnf needs-restarting -r
REBOOT_STATUS=$?
set -e

case "$REBOOT_STATUS" in

    0)
        log "No system reboot required."
        ;;

    1)
        log "A system reboot is recommended."

        if [[ "$AUTO_REBOOT" -eq 1 ]]; then
            log "Automatic reboot enabled. Rebooting."
            systemctl reboot
        else
            log "Automatic reboot disabled. Manual reboot required."
        fi
        ;;

    *)
        log "ERROR: Reboot check failed with exit code $REBOOT_STATUS."
        exit "$REBOOT_STATUS"
        ;;

esac

log "Server maintenance completed."
