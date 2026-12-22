# Docker Deployment Architecture

## 1. Overview

The homelab uses Docker Engine and Docker Compose to deploy nine self-hosted applications. Each application or application stack is managed through an independent Compose project.

Most projects use dedicated Docker bridge networks. Immich uses multiple interconnected containers, while Uptime Kuma uses host networking.

## 2. Deployment Diagram

```mermaid
flowchart TB
    Host["Fedora Server 44"]

    Host --> Engine["Docker Engine"]

    Engine --> FB
    Engine --> Immich
    Engine --> Jelly
    Engine --> Navi
    Engine --> Rad
    Engine --> Slsk
    Engine --> Syn
    Engine --> Kuma
    Engine --> Vik

    subgraph FB["Filebrowser Quantum Compose Project"]
        FBC["Filebrowser Container"]
        FBN["filebrowser_default"]
        FBC --- FBN
    end

    subgraph Immich["Immich Compose Project"]
        IS["Immich Server"]
        ML["Machine Learning"]
        Redis["Valkey"]
        DB["PostgreSQL"]
        IN["immich_default"]

        IS --- IN
        ML --- IN
        Redis --- IN
        DB --- IN
    end

    subgraph Jelly["Jellyfin Compose Project"]
        JC["Jellyfin Container"]
        JN["jellyfin_default"]
        JC --- JN
    end

    subgraph Navi["Navidrome Compose Project"]
        NC["Navidrome Container"]
        NN["navidrome_default"]
        NC --- NN
    end

    subgraph Rad["Radicale Compose Project"]
        RC["Radicale Container"]
        RN["radicale_default"]
        RC --- RN
    end

    subgraph Slsk["slskd Compose Project"]
        SC["slskd Container"]
        SN["slskd_default"]
        SC --- SN
    end

    subgraph Syn["Syncthing Compose Project"]
        SYC["Syncthing Container"]
        SYN["syncthing_default"]
        SYC --- SYN
    end

    subgraph Kuma["Uptime Kuma Compose Project"]
        KC["Uptime Kuma Container"]
        KH["Host Network"]
        KC --- KH
    end

    subgraph Vik["Vikunja Compose Project"]
        VC["Vikunja Container"]
        VN["vikunja_default"]
        VC --- VN
    end

    classDef host fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef engine fill:#dbeafe,stroke:#2563eb,color:#172554
    classDef network fill:#ede9fe,stroke:#7c3aed,color:#3b0764
    classDef container fill:#fef3c7,stroke:#d97706,color:#78350f

    class Host host
    class Engine engine
    class FBN,IN,JN,NN,RN,SN,SYN,VN,KH network
    class FBC,IS,ML,Redis,DB,JC,NC,RC,SC,SYC,KC,VC container
```

## 3. Deployment Design

### Compose Projects

Each application is maintained through its own Compose project. This provides independent application deployment and maintenance.

### Network Isolation

Most application projects use dedicated Docker Compose bridge networks. These networks provide internal connectivity between containers belonging to the same project while separating unrelated application stacks.

Immich uses its dedicated network to connect its application server, machine-learning service, Valkey instance, and PostgreSQL database.

Uptime Kuma is an exception and uses host networking.

### Persistent Storage

Application data is maintained separately from container filesystems through bind mounts and Docker volumes.

Examples include:

- Immich media uploads and PostgreSQL data stored through host bind mounts.
- Immich model cache and Valkey data stored in named volumes.
- Navidrome's music library mounted read-only from `/srv/media/music`.
- Vikunja's database and uploaded files stored through bind mounts.

## 4. Architecture Notes

This diagram represents the deployment structure rather than every individual port, environment variable, or storage mount. Those details are documented in the individual Compose configurations under `docker/`.
