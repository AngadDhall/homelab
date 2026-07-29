# Fedora Homelab

A personal homelab built on Fedora Server 44 to learn Linux system administration, containerization, networking, self-hosting, and infrastructure management.

This project serves both as a daily-use personal server, and a platform on which to learn more about networking and Linux.

---

## Project Goals

- Learn Linux system administration
- Gain experience with Docker and Docker Compose
- Build and maintain self-hosted services
- Learn networking concepts and secure remote access
- Document infrastructure as a portfolio project

---

## Hardware

| Component | Specification |
|-----------|---------------|
| Host | 2021 Razer Blade 14 |
| CPU | AMD Ryzen 9 5900HX |
| GPU | Nvidia RTX 3070m |
| Memory | 16 GB DDR4 |
| Storage | 1 TB NVMe SSD |
| OS | Fedora Server |

---

## Software stack 

- Fedora Server
- Docker
- Docker Compose
- Tailscale
- Jellyfin
- Nextcloud
- Uptime Kuma
- Cockpit
- WinSCP (SFTP)

---

## Current Services

| Service | Purpose |
|---------|---------|
| Jellyfin | Music and Media Streaming |
| Nextcloud | Personal cloud storage |
| Uptime Kuma | Service Monitoring |
| Cockpit | Web-based Server Administration |
| SSH | Remote Administration |
| SFTP | Secure file transfer |

--- 

## Network Overview

Macbook 
- SSH
- SFTP
- Tailscale

Fedora Server 
- Jellyfin
- Nextcloud
- Uptime Kuma
- Docker

---

## Security

Current security practices include:

- Remote access through Tailscale
- Fedora firewall
- Docker container isolation
- Minimal exposed services
- Regular system updates

Future improvements:

- SSH key authentication
- Automated backups
- NAS integration
- Pi-hole or AdGuard Home
- Reverse proxy (if needed)

---

# Skills Demonstrated

- Linux system administration
- Docker Compose
- Container networking
- Self-hosting
- Remote administration
- Secure file transfers
- Service monitoring
- Infrastructure documentation
- Troubleshooting

---

## Roadmap

### Version 1.0

- Fedora Server installation
- Docker environment
- Jellyfin
- Nextcloud
- Uptime Kuma
- Tailscale
- SFTP

### Planned

- NAS integration
- Automated backups
- Learn Nextcloud administration
- Improve documentation
- Infrastructure diagrams

---

# Repository Structure

docks/
docker/
diagrams/
screenshots/

Documentation for each subsystem is available in the 'docs/' directory.

---

# Lessons Learned

During this project I learned:
- Docker networking differs from host networking
- Tailscale provides secure remote access without port forwarding
- Container volumes require careful planning for persistent data
- Reverse proxies are most effective when paired with proper DNS and hostnames.
- Good documentation is just as important as a functional deployment.

---

## License 

MIT
