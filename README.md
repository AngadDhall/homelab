# Fedora Homelab

A personal homelab built on Fedora Server 44 focused on Linux system administration, containerization, networking, infrastructure security, and self-hosted services.

The infrastructure runs on a repurposed laptop hardware and uses Docker Compose to deploy and manage a collection of self-hosted applications. Remote administration and service access are handled through Tailscale, with an emphasis on minimizing network exposure and hardening containerized workloads.

This repository documents the architecture, configuration, security practices, and ongoing maintenance of the homelab.

---

## Project Goals

- Develop practical Linux administration skills through managing a headless Fedora Server.
- Gain experience deploying and maintaining containerized applications using Docker and Docker Compose.
- Design and manage network infrastructure for remote access and service isolation.
- Implement security patches for host systems and containerized workloads.
- Build and maintain reliable self-hosted services using persistent storage.
- Document infrastructure architecture, configuration, troubleshooting, and security decisions.

---

## Why This Project?

This homelab was built as a long-term learning environment for Linux system administration, networking, containerization, and self-hosting. Rather than deploying services on cloud infrastructure, I chose to repurpose an older laptop into a headless Fedora Server to gain experience managing real hardware, maintaining long-running services, and documenting infrastructure decisions.

The server also serves practical daily-use purposes, including personal media streaming, secure remote access, and private cloud storage.

---

## Screenshots
*(Coming soon)*

---

## Hardware

| Component | Specification |
|-----------|---------------|
| Host | 2021 Razer Blade 14 |
| CPU | AMD Ryzen 9 5900HX |
| GPU | Nvidia RTX 3070m |
| Memory | 16 GB DDR4 |
| Storage | 1 TB NVMe SSD |
| Operating System | Fedora Server 44 |

---

## Software Stack 

- Fedora Server 44
- Docker Engine
- Docker Compose
- Tailscale
- Jellyfin
- Nextcloud
- Uptime Kuma
- Cockpit
- OpenSSH
- WinSCP (SFTP)

---

## Current Services

| Service | Purpose |
|---------|---------|
| Docker Compose | Container orchestration |
| Jellyfin | Music and media streaming |
| Nextcloud | Personal cloud storage |
| Uptime Kuma | Service monitoring |
| Cockpit | Web-based server administration |
| SSH | Remote administration |
| SFTP | Secure file transfer |

All services are deployed as isolated Docker containers using Docker Compose and persistent volumes for data storage.

--- 

## Network Overview

```text
                 Internet
                     │
        Apartment Network / Router
                     │
             Fedora Server
             ├────────────────────┐
             │                    │
        Docker Engine         Tailscale
             │                    │
             ├── Jellyfin      MacBook
             ├── Nextcloud     Windows PC
             ├── Uptime Kuma   iPhone
             └── Cockpit
```

---

## Security

Current security practices include:

- Remote access through Tailscale
- Fedora firewall
- Docker container isolation
- No intentionally exposed public services (remote access is provided via Tailscale)
- Regular system updates

The server is intended for private use and is not directly exposed to the public Internet.

Future improvements:

- SSH key authentication
- Automated backups
- NAS integration
- Pi-hole or AdGuard Home
- Reverse proxy (if needed)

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
