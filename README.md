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

## Screenshots
*(Coming soon)*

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
| Network Security | firewalld |
| Container Security | Read-only root filesystems, no-new-privileges, Docker's default seccomp profile |
| Infrastructure Monitoring | Uptime Kuma |
| File Synchronization | Syncthing |

---

## Current Services

| Service | Purpose |
|---------|---------|
| Filebrowser Quantum | Web-based file management and access to server storage. |
| Immich | Self-hosted photo and video management and backup. |
| Jellyfin | Self-hosted media streaming and management. |
| Navidrome | Self-hosted music streaming server. |
| Radicale | Lightweight CalDAV and CardDAV server for calendar and contact synchronization. |
| slskd | Web-based client for the Soulseek P2P file-sharing network. |
| Syncthing | Continuous file synchronization between devices. |
| Vikunja | Self-hosted task and project management. |
| Uptime Kuma | Self-hosted service availability monitoring. |

All services are deployed using Docker Compose, with persistent storage configured for application data.

--- 

## Network Overview

The homelab uses Tailscale as its exclusive network access method. All remote administration and access to self-hosted services take place over a private tailnet, regardless of whether client devices are connected to the same local network as the server.

Tailscale provides connectivity between the Fedora Server and authorized client devices without requiring router administration, public port forwarding, or public exposure of application services.

SSH is used for remote server administration, while Tailscale Serve provides HTTPS access to supported web applications. Docker handles application deployment and container networking through separate Compose-managed networks.

```text
                         Internet
                            |
                      Home Router
                            |
                     Fedora Server 44
                       /          \
                      /            \
               Docker Engine      Tailscale
                    |                 |
             Docker Compose        Tailnet
                Networks           /  |  \
                  |               /   |   \
             Self-Hosted      MacBook PC  iPhone
               Services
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
| System Call Filtering | Docker's default seccomp profile applied to containerized processes. |
| Web Access | HTTPS provided through Tailscale Serve. |

These measures reduce the homelab's attack surface and limit the privileges available to containerized applications.

###Future improvements:

| Improvement | Rationale |
|---------|---------|
| Automated Backups | Introduce a dedicated backup solution and storage. |
| NAS Integration | Expand storage capacity and centralized data management. |
| Pi-hole / AdGuard Home | Explore network-wide DNS filtering once router administration is available. |
| Reverse Proxy | Evaluate if future services require additional routing or access management. |

---

# Skills Demonstrated

- Linux system administration
- Docker & Docker Compose
- Containerized application deployment
- Networking fundamentals
- Infrastructure monitoring
- Secure remote administration
- Self-hosting
- Storage management
- Troubleshooting and debugging
- Technical documentation

---

## Roadmap

### Version 1.0

- Headless Fedora Server
- Docker Compose infrastructure
- Jellyfin media server
- Nextcloud deployment
- Uptime Kuma monitoring
- Secure remote access with Tailscale
- SSH and SFTP administration

### Version 1.1

- Improve documentation
- Learn Nextcloud administration
- Configure automatic updates

## Version 2.0

- NAS integration
- Automated backups
- Pi-hole or AdGuard Home
- Reverse proxy (optional)

---

## Current Status

**Version:** 1.0

**Status:** Stable (Personal Use)

---

# Repository Structure

`docs/`          Project documentation
`docker/`        Docker Compose configurations
`diagrams/`      Network and architecture diagrams
`screenshots/`   Images of deployed services

Documentation for each subsystem is available in the `docs/` directory.

---

# Lessons Learned

Key lessons from this project include:
- Docker networking differs from traditional host networking.
- Tailscale enables secure remote access without port forwarding.
- Persistent container volumes require careful storage planning.
- Reverse proxies work best with proper DNS and hostnames.
- Clear documentation is just as important as a functional deployment.

---

## Technical Highlights
- Headless Fedora Server deployment
- Docker Compose for service orchestration
- Persistent container storage
- Secure remote access through Tailscale
- SSH/SFTP administration
- Service health monitoring with Uptime Kuma
- Self-hosted media streaming with Jellyfin
- Private cloud storage with Nextcloud

---

## License 

MIT
