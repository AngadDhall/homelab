# Container Security Architecture

## 1. Overview

The homelab uses multiple Docker and Linux security mechanisms to reduce container privileges, restrict filesystem access, and limit unnecessary access to host resources.

Security controls are applied according to application requirements. Not every container uses every available hardening mechanism.

## 2. Security Architecture Diagram

```mermaid
flowchart TB
    Host["Fedora Server Host"]

    subgraph Docker["Docker Engine"]
        Runtime["Container Runtime"]
        Seccomp["Default Docker seccomp profile"]
        Isolation["Container Isolation"]

        Runtime --> Seccomp
        Runtime --> Isolation
    end

    Host --> Docker

    subgraph Universal["Controls Applied Across Current Containers"]
        ReadOnly["Read-only Root Filesystem"]
        Tmpfs["Temporary Writable tmpfs Mounts"]
        SeccompActive["Seccomp Filtering Enabled"]
    end

    subgraph Selective["Additional Controls Where Configured"]
        NNP["no-new-privileges"]
        Caps["Capability Restrictions"]
        Users["Explicit Container Users"]
    end

    subgraph Storage["Persistent Storage"]
        Bind["Bind Mounts"]
        Volumes["Docker Volumes"]
        ReadOnlyMount["Read-only Mounts Where Appropriate"]
    end

    Isolation --> Universal
    Isolation --> Selective
    Isolation --> Storage

    ReadOnly --> Tmpfs
    ReadOnly --> Storage

    classDef host fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef engine fill:#dbeafe,stroke:#2563eb,color:#172554
    classDef universal fill:#ede9fe,stroke:#7c3aed,color:#3b0764
    classDef selective fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef storage fill:#fee2e2,stroke:#dc2626,color:#7f1d1d

    class Host host
    class Runtime,Seccomp,Isolation engine
    class ReadOnly,Tmpfs,SeccompActive universal
    class NNP,Caps,Users selective
    class Bind,Volumes,ReadOnlyMount storage
```

## 3. Implemented Security Controls

### Read-only Root Filesystems

All currently deployed containers use read-only root filesystems. This restricts modifications to the container's root filesystem while allowing explicitly mounted writable storage where required.

### Seccomp Filtering

All currently deployed containers operate with seccomp filtering enabled using Docker's default seccomp profile. No custom seccomp profile is currently deployed.

### no-new-privileges

The `no-new-privileges` security option is explicitly enabled for Filebrowser Quantum and Radicale.

### Linux Capabilities

Filebrowser Quantum uses `cap_drop: ALL` to remove Linux capabilities from its container.

### Container Users

Explicit container users are configured where appropriate:

- Navidrome: UID 1000, GID 1000.
- slskd: UID 1000, GID 1000.
- Vikunja: UID 1000.

Filebrowser Quantum and Radicale also run under their respective image-defined application users.

### Filesystem Mounts

Temporary writable directories are provided through tmpfs mounts. Persistent application data is maintained through bind mounts and Docker volumes.

Navidrome's music library and Radicale's configuration directory are mounted read-only.

## 4. Security Limitations

The deployment uses Docker's default seccomp profile rather than a custom profile. Rootless Docker has also been deferred.

Security controls are not identical across all containers. Their configuration is determined by application requirements and compatibility.
