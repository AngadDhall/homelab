# Maintenance and Operations

## 1. Overview

Routine maintenance is performed to keep the homelab's host operating system, containerized applications, and supporting infrastructure functional and up to date.

Maintenance combines automated update procedures with manual operational checks. A custom maintenance script automates Fedora package updates and Docker Compose project updates, while Docker Compose commands remain available for individual service management and troubleshooting.

Uptime Kuma provides service availability monitoring, while Docker logs and status commands are used to investigate operational issues.

This document describes the maintenance procedures currently used to update, monitor, troubleshoot, and maintain the homelab infrastructure.

## 2. Container Maintenance

### Image Updates

Individual container images can be updated manually using Docker Compose. This allows specific applications to receive updates without requiring unrelated services to be redeployed.

The standard manual update workflow consists of:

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

This approach allows individual application stacks to be updated independently of the scheduled maintenance process.

### Automated Updates

Routine container image updates are also handled by a custom maintenance script located at `/usr/local/sbin/server-update.sh`.

The script automatically discovers Docker Compose projects within `/srv/docker` by checking immediate subdirectories for supported Compose configuration filenames:

- `compose.yaml`
- `compose.yml`
- `docker-compose.yaml`
- `docker-compose.yml`

Each discovered project is updated using:

```bash
docker compose pull
docker compose up -d
```

This provides a centralized method for updating deployed container images without requiring each application stack to be managed individually.

The script uses `flock` to prevent overlapping update executions. If another maintenance process is already running, subsequent executions exit without starting another update cycle.

The script also uses Bash error handling to terminate execution when an update command fails, preventing subsequent maintenance operations from proceeding after an unsuccessful update.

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

The Fedora Server host is maintained through periodic package updates using DNF. These updates are performed automatically by the server maintenance script.

The script executes the following command:

```bash
dnf upgrade --refresh -y
```

This refreshes repository metadata and applies available package updates without requiring interactive confirmation.

Manual package updates can also be performed using:

```bash
sudo dnf upgrade --refresh
```

### Automated Maintenance Scheduling

Routine maintenance is scheduled through a systemd service and timer.

The `server-update.service` unit executes the maintenance script as root, while `server-update.timer` schedules its execution every Monday at 09:00.

The timer uses `Persistent=true`, allowing a missed scheduled execution to be triggered when the timer becomes active again.

The relevant systemd configuration files are:

- `/etc/systemd/system/server-update.service`
- `/etc/systemd/system/server-update.timer`

The timer can be inspected using:

```bash
systemctl status server-update.timer
systemctl list-timers server-update.timer
```

The maintenance service can be inspected using:

```bash
systemctl status server-update.service
journalctl -u server-update.service
```

The service is configured as a one-shot systemd unit with root privileges and an unlimited startup timeout. It also requires Docker and waits for network connectivity before execution.

### Host Reboots

The server is rebooted when necessary, including when system updates require a restart or when troubleshooting calls for it.

Manual reboots can be initiated using:

```bash
sudo reboot
```

The maintenance script checks whether a reboot is recommended following package updates using `dnf needs-restarting -r`.

If a reboot is recommended, the script automatically initiates a system reboot. Automatic reboot behavior is controlled by the `AUTO_REBOOT` configuration variable, which is currently set to `1`.

If the reboot check encounters an unexpected error, the script exits with the corresponding error status rather than proceeding as though the check succeeded.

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

Container image updates are performed through the scheduled maintenance script. Images are pulled from their configured repositories and containers are recreated when necessary through Docker Compose. Individual application stacks can still be updated or managed independently when required.

Security configuration and container hardening measures are documented separately in `docker-security.md`, while network access and connectivity are covered in `networking.md`.

## 7. Limitations and Future Improvements

Routine system and container updates are automated through a scheduled maintenance script. However, the infrastructure still relies on manual operational checks and troubleshooting to verify service availability and resolve issues following updates.

The maintenance script does not independently perform application-level health checks following updates. Service availability is monitored separately through Uptime Kuma, with additional verification performed manually when necessary.

Potential improvements include:

- **Automated backups:** Implement a backup solution for important application data, configuration files, and databases.
- **Backup recovery testing:** Establish procedures for validating backup integrity and restoring application data.

These improvements would strengthen the reliability and maintainability of the infrastructure while reducing dependence on manual intervention.
