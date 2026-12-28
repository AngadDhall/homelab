# Network Architecture and Configuration

## 1. Overview

The homelab uses Tailscale as its exclusive method for remote administration and access to hosted services. The Fedora Server and authorized client devices communicate over a private Tailscale network (tailnet), allowing access across different physical networks without requiring router configuration or public port forwarding.

The network architecture combines private overlay networking, reverse-proxy functionality, Docker-managed networking, and host-level firewall controls to provide remote access while minimizing direct network exposure.

The primary networking components are:

- **Tailscale:** Private network connectivity between the server and authorized devices.
- **Tailscale Serve:** HTTPS access to supported web applications over the tailnet.
- **OpenSSH:** Remote command-line administration of the Fedora Server.
- **Docker networking:** Internal communication between containerized applications.
- **firewalld:** Host-level firewall management.

## 2. Remote Access with Tailscale

Tailscale provides private connectivity between the Fedora Server and authorized client devices, including the MacBook, desktop PC, and iPhone.

All client connections use the tailnet, regardless of whether devices are connected to the same local network as the server.

This approach provides several advantages:

- No requirement for public port forwarding.
- No direct public exposure of self-hosted application ports.
- Remote access without administering the local network router.
- Encrypted connectivity between authorized devices.
- Consistent access across different physical networks.

Tailscale is used for both remote server administration and access to supported web applications.

## 3. SSH Administration

OpenSSH is used for remote command-line administration of the Fedora Server.

SSH access is restricted to the Tailscale network and uses key-based authentication.

The SSH configuration includes the following security measures:

- Root login is disabled.
- Password-based SSH authentication is not used.
- Authentication relies on SSH keys.
- Remote SSH access takes place over the private tailnet.

This configuration limits SSH access to authorized devices and avoids exposing the SSH service directly to the public internet.

## 4. Web Application Access

Tailscale Serve provides HTTPS access to supported web applications over the private tailnet. It functions as a reverse proxy, accepting HTTPS requests from authorized tailnet clients and forwarding them to the corresponding application services on the server.

Each configured Serve endpoint listens on a dedicated HTTPS port and proxies incoming requests to a local application destination. Most of these destinations are host ports published by Docker and bound to the loopback interface (`127.0.0.1`).

This architecture separates the client-facing HTTPS endpoint from the application service itself. Applications do not need to listen directly on the server's external network interfaces to be accessible remotely.

### Tailscale Serve Endpoints

| Application | HTTPS Port | Local Destination |
|---|---:|---|
| Navidrome | 8443 | `127.0.0.1:4533` |
| Jellyfin | 8444 | `127.0.0.1:8096` |
| Uptime Kuma | 8445 | `127.0.0.1:3001` |
| Filebrowser Quantum | 8446 | `127.0.0.1:8082` |
| Linkding | 8447 | `127.0.0.1:8083` |
| Syncthing Web UI | 8448 | `127.0.0.1:8384` |
| Immich | 8450 | `127.0.0.1:2283` |
| Radicale | 8451 | `127.0.0.1:5232` |
| Vikunja | 8452 | `127.0.0.1:3456` |

All configured endpoints are restricted to the tailnet. The listed Syncthing endpoint provides access to its web interface; it does not describe every network port or protocol used by that application.

### Access Flow

1. An authorized client establishes connectivity to the server through Tailscale.
2. The client sends an HTTPS request to the application's Tailscale Serve endpoint.
3. Tailscale Serve terminates the client-facing HTTPS connection and proxies the request to the configured local destination.
4. The local application processes the request and returns its response through the proxy to the client.


## 5. Docker Networking

Self-hosted applications are deployed using Docker Compose. Each application stack uses its own Docker-managed bridge network, allowing containers within the same stack to communicate internally.

Docker Compose creates project-scoped networks for application stacks, providing logical separation between unrelated services. Containers belonging to the same application stack can communicate through their respective networks without requiring direct connectivity to other application stacks.

Immich's application server, machine-learning service, PostgreSQL database, and Redis service share the `immich_default` network.

Most web application ports are published on the host's loopback interface (`127.0.0.1`) rather than on all network interfaces. Docker forwards connections received on these host ports to the corresponding container ports, while the loopback binding prevents those published ports from being directly accessed through the server's other network interfaces.

Docker port publishing is distinct from router-level port forwarding. Docker maps a port on the host to a port inside a container, whereas router port forwarding directs incoming external traffic to a device on the local network. This deployment uses Docker port publishing for local service access but does not configure inbound port forwarding on the network router.

Tailscale Serve uses these local host ports as backend destinations, providing an HTTPS access layer for authorized tailnet clients without requiring the application ports themselves to be exposed on the tailnet interface.

Uptime Kuma is an exception: it uses Docker host networking rather than a separate bridge network. This allows the container to share the host's network namespace.

Docker networking and Tailscale Serve work together to provide access to supported applications without requiring their web interfaces to be directly exposed to the local network.

## 6. Host Firewall and Network Exposure

The Fedora Server uses `firewalld` for host-level firewall management.

The active firewall configuration assigns network interfaces to separate zones:

- `FedoraServer` manages the physical Wi-Fi interface (`wlp2s0`).
- `tailscale` manages the Tailscale network interface (`tailscale0`) and permits SSH access.
- `docker` is assigned to Docker bridge interfaces and uses an `ACCEPT` target.

Most web application ports are published on the host's loopback interface (`127.0.0.1`) rather than on all network interfaces. Tailscale Serve provides HTTPS access to supported applications over the private tailnet.

Docker manages its own networking and firewall rules, including rules associated with published container ports. Consequently, firewalld zone configuration alone does not describe or determine all Docker traffic paths. Host firewall settings, Docker-managed rules, and container port bindings must be considered together when evaluating network exposure.

The overall configuration is designed to minimize direct network exposure while maintaining remote access to the server and its applications through Tailscale.

## 7. Security Considerations

The networking architecture prioritizes private remote access, limited network exposure, and separation between application stacks.

Key security considerations include:

- Restricting remote administration and application access to the private Tailscale network.
- Avoiding direct public exposure of self-hosted applications.
- Using SSH key-based authentication and disabling root login.
- Binding most application ports to the host's loopback interface.
- Separating application stacks through Docker-managed networks.
- Managing host-level network access through firewalld.

These measures reduce unnecessary network exposure and help limit access to the server and its hosted applications.

## 8. Future Improvements

Potential networking improvements include:

- Further review and refinement of host firewall rules.
- More detailed documentation of Docker network configurations.
- Evaluation of network-wide DNS filtering through Pi-hole or AdGuard Home if router administration becomes available.
- Evaluation of more granular network access controls between containerized services.
