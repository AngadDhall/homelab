# Docker Security and Hardening

## 1. Overview

The homelab uses Docker Compose to deploy and manage its self-hosted applications. Container security is an important part of the infrastructure design, with an emphasis on limiting unnecessary privileges, restricting filesystem access, and maintaining separation between application services.

The container hardening strategy incorporates several Docker and Linux security mechanisms:

- Read-only container root filesystems.
- Restricted container privileges.
- Linux security controls, including seccomp and `no-new-privileges`.
- Reduced Linux capabilities where appropriate.
- Dedicated writable volumes and temporary filesystems for application data.
- Explicit container user configuration where appropriate.

These measures are intended to reduce the potential impact of a compromised application or container.

## 2. Container Isolation and Privileges

Docker uses Linux kernel features, including namespaces and cgroups, to isolate containers and manage their resource usage.

Each application stack is deployed through Docker Compose, with containers running under Docker's standard isolation model.

None of the currently deployed containers use privileged mode. This avoids granting containers the broad host-level access associated with privileged execution.

Container processes run under their configured application users where specified. For example, Navidrome explicitly use UID and GID `1000:1000`, while Vikunja uses UID `1000`. Containers without an explicit user override rely on the default user configuration defined by their respective images.

The `no-new-privileges` security option is explicitly enabled for Filebrowser Quantum and Radicale. This prevents processes within those containers from gaining additional privileges through mechanisms such as setuid or setgid executables.

## 3. Read-Only Root Filesystems

All currently deployed containers use Docker's `read_only` configuration to mount their root filesystems as read-only.

This restricts applications from modifying files within the container's root filesystem during normal operation. This helps limit opportunities for an application to modify or establish persistence within the container's root filesystem, while reducing the amount of writable filesystem space available to a compromised application.

Because applications still require writable locations for temporary files and persistent data, the deployment uses separate writable storage locations:

- **tmpfs mounts:** Temporary writable filesystems are provided for locations such as `/tmp`. These are stored in memory rather than persisted as part of the container's root filesystem.
- **Bind mounts:** Application configuration and persistent data are stored in designated host directories.
- **Docker volumes:** Persistent application data and databases are stored in managed volumes where appropriate.

Where practical, individual mounts are also restricted to read-only access. For example, Navidrome's music library is mounted read-only, preventing the application from modifying the underlying media files through that mount.

This approach maintains a read-only container root filesystem while allowing applications to retain the writable storage required for normal operation.

## 4. Linux Security Controls

Docker applies several Linux security mechanisms to container processes.

### Seccomp

Docker's default seccomp profile restricts access to potentially dangerous system calls, reducing the kernel functionality exposed to container processes.

No custom seccomp profile is currently deployed. Runtime verification confirmed that all currently deployed containers operate with seccomp filtering enabled, consistent with Docker's default seccomp configuration.

### No New Privileges

The `no-new-privileges` security option is explicitly configured for Filebrowser Quantum and Radicale. This prevents processes from acquiring additional privileges through privilege-escalation mechanisms such as setuid and setgid executables.

### Linux Capabilities

Linux capabilities divide traditionally broad root privileges into more granular permissions.

Filebrowser Quantum is configured with `cap_drop: ALL`, removing all Linux capabilities from the container. Other containers retain Docker's default capability configuration unless otherwise specified.

### Privileged Execution

No currently deployed container uses Docker's privileged mode. Containers therefore do not receive the broad collection of additional host-level permissions associated with privileged execution.

## 5. Storage and Volume Permissions

Container storage is configured to separate persistent application data from the container's root filesystem.

Docker bind mounts and named volumes provide persistent storage for application configuration, databases, media, and other application data. These locations remain available independently of the container's lifecycle.

Temporary writable storage is provided through `tmpfs` mounts. These mounts allow applications to write temporary files without making their root filesystems writable. Most containers use `/tmp` for this purpose, while Immich also uses additional temporary mounts for runtime and application-specific directories.

Where practical, volume permissions are restricted to limit unnecessary write access:

- Navidrome mounts its music library as read-only.
- Radicale mounts its configuration directory as read-only.
- Application data and configuration are stored in dedicated bind mounts or Docker volumes.
- Immich uses separate persistent storage for its database, Redis data, and machine-learning cache.

This separation helps preserve application data while limiting the writable filesystem locations available to container processes.

## 6. Image and Container Management

Container image updates are managed through a custom maintenance script that automates routine updates across deployed Docker Compose projects.

The script is located at [`scripts/server-update.sh`](../scripts/server-update.sh) in the repository and is executed through a systemd service and timer on the Fedora Server host.

During execution, the script discovers Docker Compose projects within `/srv/docker`, retrieves updated images using `docker compose pull`, and recreates containers using `docker compose up -d`.

This centralized approach simplifies routine image maintenance while retaining the ability to manage and update individual application stacks independently through Docker Compose.

The maintenance script also updates Fedora packages and checks whether a system reboot is recommended following updates. Additional details about its execution, scheduling, and behavior are documented in `maintenance.md`.

Container image updates do not include independent application-level health verification. Service availability is monitored separately through Uptime Kuma, with additional checks performed manually when necessary.

## 7. Security Verification

Container security settings are verified through Docker inspection commands and Linux runtime information.

The following checks have been used to confirm the applied security controls:

- **Read-only root filesystems:** Docker inspection confirms that all running containers have `ReadonlyRootfs=true`.
- **Privileged execution:** Docker inspection confirms that no running containers use privileged mode.
- **Security options:** Docker inspection identifies explicitly configured security options, including `no-new-privileges`.
- **Linux capabilities:** Docker inspection confirms that Filebrowser Quantum drops all Linux capabilities.
- **Seccomp filtering:** The `/proc/<PID>/status` interface confirms that all running containers operate with seccomp filtering enabled.

Runtime seccomp verification reports `Seccomp: 2` and `Seccomp_filters: 1` for all currently deployed containers, consistent with Docker's default seccomp filtering.

These checks provide a way to verify that the intended security controls are active in running containers rather than relying exclusively on the Compose configuration files.

## 8. Limitations and Future Improvements

The current deployment incorporates several container hardening measures and automated maintenance procedures, but additional security improvements remain possible.

Potential future improvements include:

- **Rootless Docker:** Running the Docker daemon and containers without root-level daemon privileges to reduce the potential impact of container or daemon compromise.
- **More granular capability restrictions:** Reviewing the default Linux capability set and dropping unnecessary capabilities from individual containers.
- **Additional security restrictions:** Evaluating further container-level restrictions, including more specific seccomp policies and filesystem permissions.

Rootless Docker is not currently implemented. It has been deferred because of the additional configuration and compatibility considerations involved with the existing deployment.

These improvements may be evaluated as the homelab infrastructure develops and its security requirements change.
