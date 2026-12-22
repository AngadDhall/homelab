# Network Architecture

## 1. Overview

The homelab uses Tailscale as its exclusive method for remote administration and access to hosted services. Tailscale provides private network connectivity between authorized client devices and the Fedora Server host.

Tailscale Serve provides HTTPS access to web applications by forwarding requests to services listening on local host ports. Docker Compose manages application containers and their associated networks.

## 2. Network Architecture Diagram

```mermaid
flowchart TB
    subgraph Clients["Authorized Client Devices"]
        Mac["MacBook Pro"]
        Other["Other Authorized Devices"]
    end

    subgraph Tailnet["Private Tailscale Network"]
        TS["Encrypted Tailscale Connectivity"]
    end

    subgraph Host["Fedora Server Host"]
        Firewall["firewalld<br/>Host Firewall"]

        Serve["Tailscale Serve<br/>HTTPS Endpoints"]

        subgraph Local["Host Loopback Interface"]
            P1["127.0.0.1:4533"]
            P2["127.0.0.1:8096"]
            P3["127.0.0.1:3001"]
            P4["127.0.0.1:8082"]
            P5["127.0.0.1:8384"]
            P6["127.0.0.1:5030"]
            P7["127.0.0.1:2283"]
            P8["127.0.0.1:5232"]
            P9["127.0.0.1:3456"]
        end

        Docker["Docker Engine"]
    end

    subgraph Apps["Docker Applications"]
        Nav["Navidrome"]
        Jelly["Jellyfin"]
        Kuma["Uptime Kuma"]
        FB["Filebrowser Quantum"]
        Syn["Syncthing Web UI"]
        Slsk["slskd Web UI"]
        Imm["Immich"]
        Rad["Radicale"]
        Vik["Vikunja"]
    end

    Mac --> TS
    Other --> TS
    TS --> Serve

    Serve --> P1 --> Nav
    Serve --> P2 --> Jelly
    Serve --> P3 --> Kuma
    Serve --> P4 --> FB
    Serve --> P5 --> Syn
    Serve --> P6 --> Slsk
    Serve --> P7 --> Imm
    Serve --> P8 --> Rad
    Serve --> P9 --> Vik

    Docker -.-> Apps

    classDef client fill:#dbeafe,stroke:#2563eb,color:#172554
    classDef network fill:#ede9fe,stroke:#7c3aed,color:#3b0764
    classDef host fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef service fill:#fef3c7,stroke:#d97706,color:#78350f

    class Mac,Other client
    class TS network
    class Firewall,Serve,Docker host
    class Nav,Jelly,Kuma,FB,Syn,Slsk,Imm,Rad,Vik service
```

## 3. Network Design

- **Tailscale:** Provides private connectivity between authorized client devices and the server.
- **firewalld:** Provides host-level firewall management and traffic policy. It is separate from the application request path shown in the diagram.
- **Tailscale Serve:** Handles HTTPS access and proxies requests to local application endpoints.
- **Docker Engine:** Manages container networking and application deployment.
- **Loopback bindings:** The listed web application ports are bound to the host's local interface, rather than being directly exposed on the host's network interfaces.

Syncthing and slskd are represented by their web interfaces only. Their other communication protocols and published ports are not represented in this diagram.

The deployment does not rely on router-level inbound port forwarding.
