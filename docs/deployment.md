# Deployment and Configuration

## 1. Overview

The homelab is deployed on a Fedora Server host using Docker Engine and Docker Compose. Each self-hosted application is managed through a dedicated Docker Compose project, allowing services to be configured, deployed, and maintained independently.

The deployment is organized around several principles:

- Separate Compose projects for individual applications and application stacks.
- Persistent application data stored separately from container filesystems.
- Separate Docker networks to organize application communication and limit unnecessary connectivity between stacks.
- Environment-based configuration where supported by individual applications.
- Tailscale for remote administration and access to hosted services.

This document describes the deployment environment, application configuration, storage organization, and procedures used to deploy and verify the homelab services.

## 2. Deployment Environment

The infrastructure runs on a repurposed Razer Blade 14 laptop running Fedora Server 44.

The host operates as a headless server, with Docker Engine providing container runtime functionality and Docker Compose managing application deployments.

### Hardware

| Component | Specification |
|---|---|
| System | Razer Blade 14 (2021) |
| CPU | AMD Ryzen 9 5900HX |
| GPU | NVIDIA RTX 3070 Laptop GPU |
| Memory | 16 GB DDR4 |
| Storage | 1 TB NVMe SSD |
| Operating System | Fedora Server 44 |

### Software Stack

- **Operating System:** Fedora Server 44
- **Container Runtime:** Docker Engine
- **Container Orchestration:** Docker Compose
- **Remote Access:** Tailscale
- **Host Firewall:** firewalld

Docker Compose is used to define application services, container settings, persistent storage, and network configuration. Each application stack can be managed independently without requiring the entire homelab to be redeployed.

## 3. Directory Structure

Application deployment files and application-specific persistent data are primarily organized under `/srv/docker` on the Fedora host. Additional shared media and document directories are maintained separately under `/srv/media`.

Each application or application stack has its own directory containing its Docker Compose configuration and, where applicable, supporting configuration files and persistent data directories.

The current deployment includes the following Compose projects:

| Application | Deployment Directory | Compose File |
|---|---|---|
| Filebrowser Quantum | `filebrowser-quantum/` | `compose.yml` |
| Immich | `immich/` | `docker-compose.yml` |
| Jellyfin | `jellyfin/` | `compose.yml` |
| Navidrome | `navidrome/` | `compose.yml` |
| Radicale | `radicale/` | `compose.yml` |
| Linkding | `linkding/` | `compose.yml` |
| Syncthing | `syncthing/` | `compose.yml` |
| Uptime Kuma | `uptime-kuma/` | `compose.yml` |
| Vikunja | `vikunja/` | `compose.yml` |

This organization keeps application configurations separate and allows individual Compose projects to be managed from their respective directories.

Persistent application data is maintained through Docker bind mounts and named volumes, depending on the requirements of each application. This allows data to remain available independently of individual container lifecycles.

The GitHub repository maintains documentation and reference configurations for the deployment. Published configuration files may omit sensitive values or environment-specific settings and should not be assumed to be exact copies of the live server configuration.

## 4. Docker Compose Configuration

Docker Compose is used to define and manage each application deployment through YAML configuration files.

Each Compose project describes the containers required by an application, including:

- Container images and versions.
- Environment variables and application settings.
- Port mappings and network attachments.
- Persistent bind mounts and named volumes.
- Container security settings and filesystem restrictions.
- Restart policies and other runtime configuration.

Each application stack is managed independently from its respective deployment directory. This allows individual services to be started, stopped, updated, and recreated without requiring changes to unrelated application stacks.

Compose configuration files also provide a centralized definition of each deployment, making it easier to review application settings and maintain consistent configurations.

## 5. Deployment Procedure

Application stacks are deployed and managed individually from their respective directories under `/srv/docker`.

The standard deployment workflow uses Docker Compose to retrieve the configured container images and create or recreate the application containers.

### Deploying or Updating a Service

The following commands demonstrate the deployment workflow using Jellyfin as an example:

```bash
cd /srv/docker/jellyfin
docker compose pull
docker compose up -d
```

The commands perform the following operations:

1. **Navigate to the application directory:** Changes the working directory to the location containing the application's Compose configuration.
2. **Pull container images:** Retrieves the configured images from their respective registries.
3. **Deploy the application:** Creates or recreates containers in detached mode when required by changes to the Compose configuration or container images.

The `-d` flag allows containers to run in the background after deployment.

This workflow can be applied to other application stacks by navigating to their respective deployment directories.

## 6. Application Configuration

Application configuration is managed through a combination of Docker Compose environment variables, external environment files, and mounted configuration directories.

### Environment Variables

Environment variables are defined within individual Compose configurations to control application behavior and deployment settings.

Some services use variable substitution to reference values supplied externally rather than embedding them directly in Compose files. This is particularly relevant for sensitive settings such as application secrets and database credentials.

Immich and Vikunja maintain dedicated `.env` files in their respective deployment directories. These files supply configuration values used by their Docker Compose projects.

Immich also explicitly references external environment files for its application services.

### Configuration Files

Applications that support file-based configuration use dedicated directories mounted into their respective containers through Docker bind mounts.

For example:

- Jellyfin maintains its application configuration in a dedicated host directory.
- Radicale mounts its configuration directory into the container as read-only.
- Syncthing maintains its configuration in a dedicated host directory.

This separates application configuration from the container filesystem and allows settings to persist when containers are recreated.

### Sensitive Configuration

Sensitive values, including application secrets and database credentials, are supplied through environment variables or external configuration files rather than being documented as literal values.

Credentials and other sensitive configuration values should not be committed to the public GitHub repository. Published reference configurations should use placeholders or environment variable substitution where appropriate.

## 7. Storage and Persistent Data

Persistent application data is stored separately from container filesystems using Docker bind mounts and volumes. This allows application data to remain available independently of container recreation or image updates.

### Bind Mounts

Bind mounts connect directories on the host filesystem to specific paths inside containers. They are used throughout the deployment to provide persistent application configuration, databases, media libraries, and other application data.

Application-specific directories are generally maintained alongside their respective Compose files under `/srv/docker`, keeping deployment configuration and persistent data organized by service.

Additional host directories are used where applications require access to shared media or documents. For example, Navidrome accesses the music library under `/srv/media/music`, while Syncthing accesses a dedicated documents directory under `/srv/media`.

### Docker Volumes

Docker-managed volumes are used where appropriate to maintain persistent application data independently of container lifecycles.

Immich uses named volumes for Valkey data and its machine-learning model cache. Its PostgreSQL database uses a separate host directory through a bind mount.

Syncthing also uses an anonymous Docker volume for `/var/syncthing`, alongside its explicitly configured configuration and documents mounts.

### Temporary Storage

Temporary writable storage is provided through `tmpfs` mounts for locations such as `/tmp`. These filesystems provide temporary storage without requiring the container's root filesystem to be writable.

Immich also uses additional temporary mounts for application-specific runtime requirements.

This storage arrangement separates persistent application data from temporary runtime files and container filesystems.

## 8. Networking and Service Connectivity

Docker networking manages communication between containers and provides connectivity between hosted applications and the Fedora host.

### Docker Networks

Most application stacks use dedicated Docker Compose bridge networks. These networks provide connectivity between services belonging to the same application stack while keeping unrelated stacks logically separated.

For example, Immich deploys multiple containers that communicate over its dedicated `immich_default` network. This allows its application server, machine-learning service, database, and Valkey instance to communicate internally.

Uptime Kuma is an exception and uses host networking rather than a dedicated Compose bridge network. This allows the container to share the host's network namespace.

### Port Publishing

Application ports are published to the host where local access is required. Most web application ports are explicitly bound to the loopback interface (`127.0.0.1`), limiting direct access through the host's other network interfaces.

Syncthing additionally publishes synchronization ports for device-to-device communication, including TCP and UDP port `22000` and UDP port `21027`.

Docker port publishing maps host ports to container ports and is distinct from router-level port forwarding.

### Remote Access

Tailscale provides remote connectivity to the homelab. Tailscale Serve is used to provide HTTPS access to supported web applications by forwarding incoming requests to their configured local application endpoints.

This allows authorized devices on the tailnet to access hosted services without requiring public inbound port forwarding on the network router.

Additional details about Docker networking, firewall configuration, port bindings, and Tailscale Serve are documented in [networking.md](networking.md).

## 9. Post-Deployment Verification

After deploying or updating an application stack, container status and application functionality are checked to confirm that services have started successfully.

### Container Status

Docker Compose provides a summary of the containers associated with an application stack:

```bash
docker compose ps
```

This displays container states, port mappings, and health information where available.

For a broader view of the homelab, all running containers can be listed using:

```bash
docker ps
```

### Container Logs

Application logs are inspected to identify startup errors, configuration problems, and other runtime issues.

The following command displays logs for the current Compose project:

```bash
docker compose logs
```

To follow logs in real time:

```bash
docker compose logs -f
```

### Service Availability

After confirming that containers are running, the corresponding application interfaces are checked to verify that services are accessible.

For web applications, this includes checking their interfaces through the configured Tailscale Serve endpoints. Applications that provide synchronization or other background functionality are also checked to confirm that their expected services are operating.

These checks help identify deployment problems before considering an application update or deployment complete.
