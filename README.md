# Fedora Homelab

A personal homelab built on Fedora Server 44, focused on Linux system administration, containerization, networking, infrastructure security, and self-hosted services.

The infrastructure runs on repurposed laptop hardware and uses Docker Compose to deploy and manage a collection of self-hosted applications. Remote administration and service access are handled through Tailscale, with an emphasis on minimizing network exposure and hardening containerized workloads.

This repository documents the architecture, configuration, security practices, and ongoing maintenance of the homelab.

---

## Project Goals

- Develop practical Linux administration skills through managing a headless Fedora Server.
- Gain experience deploying and maintaining containerized applications using Docker and Docker Compose.
- Design and manage network infrastructure for remote access and service isolation.
- Implement security practices for host systems and containerized workloads.
- Build and maintain reliable self-hosted services using persistent storage.
- Document infrastructure architecture, configuration, troubleshooting, and security decisions.

---

## Security Rationale

Because this homelab hosts personal services and data, limiting access to trusted devices was a primary design consideration. Exposing services through conventional public port forwarding would make their network endpoints reachable from the public internet, increasing their exposure to automated scanning, unauthorized access attempts, and potential exploitation.

The addition of a server also introduces new attack surface through its operating system, network services, containerized applications, exposed ports, and software dependencies. Rather than treating the server as inherently trusted, I approached it as an additional system that needed to be secured and maintained.

To reduce unnecessary exposure, I implemented Tailscale as the exclusive method of remote access, avoiding direct public exposure of application services. I also applied host-level and container-level security controls, including firewall configuration, SSH hardening, read-only container filesystems, privilege restrictions, and seccomp filtering.

The goal was not to eliminate the attack surface entirely, which is not realistic, but to minimize unnecessary exposure, restrict available privileges, and reduce the potential impact of a compromised component.

---

## Professional Relevance

Although this infrastructure is designed for personal use rather than enterprise-scale deployment, the security principles and operational practices involved are applicable to professional infrastructure and systems administration.

Deploying and maintaining the homelab has provided practical experience identifying the attack surface introduced by new services, evaluating their network and privilege requirements, and applying controls to reduce unnecessary exposure. These considerations are relevant when deploying applications, managing infrastructure, and maintaining production systems.

In a professional environment, I would apply the same approach by evaluating the security implications of infrastructure changes, following the principle of least privilege, limiting unnecessary network access, and considering how new services and dependencies affect the overall security posture of an environment.

The project has also provided practical experience balancing security controls with application compatibility, availability, and maintainability—an important consideration when hardening systems that must remain operational.

---

## Screenshots
![fastfetch](screenshots/host/host-system.png)
![Docker Containers](screenshots/host/docker-containers.png)
![Container Security](screenshots/security/container-security.png)
![Filebrowser Quantum](screenshots/services/filebrowser-quantum.png)
![Immich](screenshots/services/immich.png)
![Jellyfin](screenshots/services/jellyfin.png)
![Linkding](screenshots/services/linkding.png)
![Navidrome](screenshots/services/navidrome.png)
![Radicale](screenshots/services/radicale.png)
![Syncthing](screenshots/services/syncthing.png)
![Uptime Kuma](screenshots/services/uptime-kuma.png)
![Vikunja](screenshots/services/vikunja.png)

---

## Hardware

| Component | Specification |
|-----------|---------------|
| Host | 2021 Razer Blade 14 |
| CPU | AMD Ryzen 9 5900HX |
| GPU | NVIDIA GeForce RTX 3070 Laptop GPU |
| Memory | 16 GB DDR4 |
| Storage | 1 TB NVMe SSD |
| Operating System | Fedora Server 44 |

---

## Software Stack

| Category | Technologies |
|-----------|---------------|
| Operating System | Fedora Server 44 |
| Containerization | Docker Engine, Docker Compose |
| Networking & Remote Access | Tailscale, OpenSSH |
| Network Security | `firewalld` |
| Container Security | Read-only root filesystems, `no-new-privileges`, Docker's default `seccomp` profile |
| Service Management | systemd |
| Automation | Bash |

---

## Current Services

| Service | Purpose |
|---------|---------|
| Filebrowser Quantum | Web-based file management and access to server storage. |
| Immich | Self-hosted photo and video management and backup. |
| Jellyfin | Self-hosted media streaming and management. |
| Navidrome | Self-hosted music streaming server. |
| Radicale | Lightweight CalDAV and CardDAV server for calendar and contact synchronization. |
| Linkding | Self-hosted bookmark management |
| Syncthing | Continuous file synchronization between devices. |
| Uptime Kuma | Self-hosted service availability monitoring. |
| Vikunja | Self-hosted task and project management. |

All services are deployed using Docker Compose, with persistent storage configured for application data.

--- 

## Network Overview

The homelab uses Tailscale as its exclusive network access method. All remote administration and access to self-hosted services take place over a private tailnet, regardless of whether client devices are connected to the same local network as the server.

Tailscale provides connectivity between the Fedora Server and authorized client devices without requiring router administration, public port forwarding, or public exposure of application services.

SSH is used for remote server administration, while Tailscale Serve provides HTTPS access to supported web applications. Docker handles application deployment and container networking through separate Compose-managed networks.

```mermaid
flowchart TB
    subgraph Host["Fedora Server 44"]
        Server["Fedora Server<br/>Host System"]

        Server --> Docker["Docker Engine"]
        Docker --> Compose["Docker Compose"]
        Compose --> Networks["Separate Compose Networks"]
        Networks --> Services["Self-Hosted Services"]

        Server --> TS["Tailscale"]
        Server --> SSH["OpenSSH"]
        TS --> Serve["Tailscale Serve"]
        Serve --> Services
    end

    subgraph Tailnet["Private Tailscale Network"]
        Mac["MacBook"]
        PC["Desktop PC"]
        Phone["iPhone"]
    end

    Mac <-.-> TS
    PC <-.-> TS
    Phone <-.-> TS

    Mac -. SSH administration .-> SSH

    classDef host fill:#dce9f9,stroke:#37699b,color:#172b43
    classDef network fill:#e5f1e7,stroke:#47804e,color:#18351d

    class Server,Docker,Compose,Networks,Services,SSH host
    class TS,Serve,Mac,PC,Phone network
```

---

## Security

Security is a consideration across the homelab's network infrastructure, host configuration, and containerized applications. The server is designed to minimize unnecessary network exposure and restrict container privileges.

| Area | Security Measures |
|---------|---------|
| Network Access | Tailscale-only access; no public port forwarding or direct public exposure of services. |
| Host Firewall | `firewalld` configured to manage host network access. |
| SSH | Root login disabled; SSH key-based authentication; SSH access restricted to the tailnet. |
| Container Filesystems | Read-only root filesystems enabled for containerized services. |
| Container Privileges | `no-new-privileges` enabled where supported. |
| System Call Filtering | Docker `seccomp` filtering enabled using the default profile. |
| Web Access | HTTPS provided through Tailscale Serve. |

These measures reduce the homelab's attack surface and limit the privileges available to containerized applications.

### Future Improvements

| Improvement | Rationale |
|---------|---------|
| Automated Backups | Introduce a dedicated backup solution and storage. |
| NAS Integration | Expand storage capacity and centralized data management. |
| Pi-hole / AdGuard Home | Explore network-wide DNS filtering once router administration is available. |
| Reverse Proxy | Evaluate if future services require additional routing or access management. |

---

## Skills Demonstrated

- Linux system administration and headless server management.
- Docker and Docker Compose deployment and maintenance.
- Network configuration and private remote access.
- Host firewall configuration and SSH hardening.
- Persistent storage management.
- Infrastructure monitoring and troubleshooting.
- Technical documentation and configuration management.
- Shell scripting and Linux system maintenance automation.
- systemd service and timer configuration.

---

## Version History & Roadmap

### Version 1.0

- Headless Fedora Server
- Docker Compose infrastructure
- Jellyfin media server
- Nextcloud deployment
- Uptime Kuma monitoring
- Secure remote access with Tailscale
- SSH and SFTP administration

### Version 1.1

- Improved project documentation.
- Expanded familiarity with Nextcloud administration.
- Configured automatic update procedures.

### Version 1.2 (Current)

**Infrastructure and Services**

- Migrated from Filebrowser to Filebrowser Quantum.
- Expanded self-hosted application stack with Immich, Navidrome, Radicale, slskd, and Vikunja.
- Removed Nextcloud from the active deployment.
- Updated Uptime Kuma from version 1 to version 2 while retaining existing monitoring data.
- Refined Docker Compose configurations and service networking.
- Implemented Automated Fedora and Docker maintenance using a custom Bash script and systemd timer.
- Added Linkding for self-hosted bookmark management.

**Network and Remote Access**

- Standardized Tailscale as the exclusive access method for all client devices.
- Configured Tailscale Serve to provide HTTPS access to supported web applications.
- Restricted SSH administration to the tailnet.
- Disabled SSH root login and configured key-based authentication.

**Container Security**

- Enabled read-only root filesystems across deployed containers.
- Implemented `no-new-privileges` where supported.
- Verified that `seccomp` filtering is active across running containers, with Docker's default profile in use.
- Reviewed and refined container configurations to maintain application compatibility with security restrictions.

**Documentation**

- Expanded project documentation covering infrastructure, networking, and security.
- Updated the README to reflect the current deployment and architecture.
- Organized repository directories for Docker configurations, diagrams, documentation, and screenshots.

### Version 2.0 (Planned)

- NAS integration
- Automated backups
- Convert Docker from rootful to rootless
- Pi-hole or AdGuard Home

---

## Current Status

**Version:** 1.2

**Status:** Operational - Personal Use

The core server infrastructure and self-hosted services are deployed and functioning. Ongoing work is focused on documentation, architecture diagrams, and future infrastructure improvements.

---

## Repository Structure

```text
homelab/
├── diagrams/       # Network and infrastructure diagrams
├── docker/         # Docker Compose configurations
├── docs/           # Technical documentation
├── screenshots/    # Screenshots of deployed services
├── .gitignore
├── LICENSE
└── README.md
```

---

## Lessons Learned

- Docker container networking and host networking require different approaches to connectivity and troubleshooting.
- Tailscale enables private remote access without requiring router configuration or public port forwarding.
- Read-only container filesystems require careful management of writable mounts and application data.
- Container security involves multiple independent controls, including `seccomp` filtering and privilege restrictions.
- Persistent storage and application configuration must be considered when updating or migrating containerized services.
- Infrastructure maintenance requires balancing security hardening with application compatibility and reliability.
- Clear documentation makes infrastructure easier to maintain, troubleshoot, and reproduce.

---

## Technical Highlights
- Repurposed laptop hardware configured as headless Fedora Server.
- Docker Compose deployment across multiple self-hosted applications.
- Separate Docker networks for individual application stacks.
- Tailnet-only remote access through Tailscale, with HTTPS service access provided by Tailscale Serve.
- SSH hardening with root login disabled and key-based authentication.
- Container hardening through read-only root filesystems, `no-new-privileges`, and Docker's default `seccomp` profile.
- Persistent storage configuration for containerized applications.
- Service availability monitoring with Uptime Kuma.
- Automated Fedora and Docker maintenance using Bash and systemd.

---

## License

Licensed under the [MIT License](LICENSE).
