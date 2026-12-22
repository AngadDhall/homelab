# Docker Compose Configurations

This directory contains sanitized reference copies of the Docker Compose configurations used to deploy and manage the homelab's self-hosted applications.

Each application or application stack is organized into its own subdirectory, with its corresponding Compose configuration file.

## Directory Structure

```text
docker/
├── filebrowser-quantum/
├── immich/
├── jellyfin/
├── navidrome/
├── radicale/
├── slskd/
├── syncthing/
├── uptime-kuma/
└── vikunja/
```

## Configuration Notes

The published Compose files are intended to represent the deployment architecture and configuration of the live infrastructure. They may differ from the actual server configurations to accommodate public documentation and remove environment-specific settings.

- Sensitive values, including credentials, passwords, and application secrets, are excluded.
- Environment variables may use placeholders or variable substitution for values supplied through external environment files.
- Host-specific paths and configuration details may be adjusted where necessary.
- Persistent application data, databases, and other runtime files are not included.

These files are provided for reference and documentation purposes. They should not be assumed to be directly deployable without supplying the required environment variables, directories, and application-specific configuration.
