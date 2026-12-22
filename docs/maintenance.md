# Maintenance and Operations

## 1. Overview

Routine maintenance is performed to keep the homelab's host operating system, containerized applications, and supporting infrastructure functional and up to date.

Maintenance activities are primarily performed manually, with Docker Compose used to manage application updates and service restarts. Uptime Kuma provides service availability monitoring, while Docker logs and status commands are used to investigate operational issues.

This document describes the maintenance procedures currently used to update, monitor, troubleshoot, and maintain the homelab infrastructure.

## 2. Container Maintenance

### Image Updates

Container images are updated manually using Docker Compose. This allows individual applications to receive updates without requiring unrelated services to be redeployed.

The standard update workflow consists of:

1. Navigate to the application's deployment directory.
2. Retrieve the configured container images, including available updates.
3. Recreate containers when required by updated images or configuration changes.
4. Verify that the application has started and is functioning correctly.

The following commands demonstrate this process:

```bash
cd /srv/docker/jellyfin
docker compose pull
docker compose up -d
```

This workflow is repeated for individual application stacks as needed.

### Container Status

Container status is checked using Docker Compose and Docker Engine commands.

```bash
docker compose ps
docker ps
```

These commands provide information about container states, running services, and published ports. They help identify containers that have stopped unexpectedly or failed to start.

### Service Restarts

Individual application stacks can be restarted through Docker Compose without restarting the entire homelab.

```bash
docker compose restart
```

When configuration changes or updated images require container recreation, `docker compose up -d` is used instead.

This approach limits disruption to unrelated applications and allows services to be managed independently.

## 3. Monitoring and Troubleshooting

### Service Monitoring

Uptime Kuma is used to monitor the availability of hosted services. Monitoring checks help identify application outages and connectivity problems.

The monitoring interface is accessible remotely through Tailscale Serve, allowing service availability to be reviewed without requiring direct access to the server.

### Container Logs

Docker logs are used to investigate application startup failures, runtime errors, and configuration problems.

The following command displays logs for the current Compose project:

```bash
docker compose logs
```

To follow logs in real time:

```bash
docker compose logs -f
```

Logs can help identify issues such as failed application initialization, missing configuration values, permission problems, and database connectivity errors.

### Troubleshooting Workflow

When an application becomes unavailable or behaves unexpectedly, the following checks are performed:

1. Check the application's monitoring status in Uptime Kuma.
2. Inspect container status using `docker compose ps` or `docker ps`.
3. Review application logs for errors or failed initialization.
4. Investigate relevant configuration, filesystem permissions, and network connectivity.
5. Restart or recreate the affected application stack when appropriate.
6. Verify that the application has recovered and is accessible through its configured access method.

This process helps isolate problems to individual services and reduces the need for unnecessary changes to the wider infrastructure.

## 4. Host Maintenance

### Operating System Updates

The Fedora Server host is maintained through periodic package updates using DNF.

System packages are updated using:

```bash
sudo dnf upgrade --refresh
```

This retrieves refreshed repository metadata and applies available package updates.

### Host Reboots

The server is rebooted when necessary, including when system updates require a restart or when troubleshooting calls for it.

```bash
sudo reboot
```

After a reboot, the host is allowed to complete startup before remote administration and application availability are checked.

### Post-Reboot Verification

Following a host reboot, the following checks are performed:

- Confirm that the server is reachable over Tailscale.
- Verify that Docker Engine is running.
- Check that expected containers have restarted successfully.
- Review Uptime Kuma for application availability.
- Confirm that hosted services are accessible through their configured Tailscale Serve endpoints.

Docker restart policies are configured to support automatic container recovery following host restarts. Post-reboot checks help identify services that did not recover as expected.
## 5. Data and Storage Maintenance

### Persistent Data

Application data is maintained separately from container filesystems through Docker bind mounts and volumes.

This allows application data to remain available across container recreation and image updates. Application-specific configuration and persistent data are generally organized under `/srv/docker`, while shared media and documents are maintained under `/srv/media`.

Additional details about storage organization and persistent data are documented in `deployment.md`.

### Backup Considerations

A formal backup and recovery system has not yet been implemented.

Although persistent application data is stored separately from container filesystems, this does not protect against host hardware failure, accidental deletion, filesystem corruption, or other forms of data loss.

Establishing a dedicated backup strategy for important application data and configuration files remains a future improvement.

## 6. Security and Configuration Maintenance

Container security settings and application configurations are maintained through their respective Docker Compose files and supporting configuration directories.

Changes to deployment configurations are applied through Docker Compose, followed by checks to confirm that affected containers start and operate correctly.

Container images are updated manually, allowing changes to be applied deliberately rather than automatically introducing new image versions into the deployment.

Security configuration and container hardening measures are documented separately in `docker-security.md`, while network access and connectivity are covered in `networking.md`.

## 7. Limitations and Future Improvements

The current maintenance approach relies primarily on manual updates and operational checks. While this provides control over application changes, several areas could be improved as the infrastructure develops.

Potential improvements include:

- **Automated backups:** Implement a backup solution for important application data, configuration files, and databases.
- **Backup recovery testing:** Establish procedures for validating backup integrity and restoring application data.
- **Update management:** Evaluate automated update notifications or other mechanisms for tracking available container image updates.

These improvements would strengthen the reliability and maintainability of the infrastructure while reducing dependence on manual intervention.
