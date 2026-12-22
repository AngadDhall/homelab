# Storage Architecture

## 1. Overview

The homelab separates application deployment files, persistent application data, and shared media storage across the Fedora Server filesystem.

Application deployment files and application-specific data are primarily maintained under `/srv/docker`, while shared media and documents are maintained under `/srv/media`.

Docker bind mounts and named volumes provide persistent storage independently of container filesystems.

## 2. Storage Architecture Diagram

```mermaid
flowchart TB
    Host["Fedora Server Host"]

    subgraph Docker["/srv/docker"]
        Compose["Application Compose Projects"]

        subgraph Navidrome["Navidrome"]
            NavData["Application Data"]
        end

        subgraph Vikunja["Vikunja"]
            VikDB["SQLite Database"]
            VikFiles["Uploaded Files"]
        end

        subgraph Other["Other Application Data"]
            AppData["Application-Specific Data Directories"]
        end
    end

    subgraph HostStorage["Host Bind-Mounted Storage"]
        Uploads["Immich Media Uploads<br/>UPLOAD_LOCATION"]
        Database["PostgreSQL Data<br/>DB_DATA_LOCATION"]
    end

    subgraph Media["/srv/media"]
        Music["Music Library"]
        Documents["Shared Documents"]
    end

    subgraph Volumes["Docker-Managed Named Volumes"]
        Valkey["Immich Valkey Data"]
        ModelCache["Immich Machine Learning Model Cache"]
    end

    subgraph Containers["Application Containers"]
        ImmichServer["Immich Server"]
        ImmichDB["PostgreSQL"]
        ImmichRedis["Valkey"]
        ImmichML["Machine Learning"]
        NavContainer["Navidrome"]
        VikContainer["Vikunja"]
        SyncContainer["Syncthing"]
    end

    Host --> Docker
    Host --> HostStorage
    Host --> Media
    Host --> Volumes

    ImmichServer --> Uploads
    ImmichDB --> Database
    ImmichRedis --> Valkey
    ImmichML --> ModelCache

    NavContainer --> NavData
    NavContainer -->|Read-only bind mount| Music

    VikContainer --> VikDB
    VikContainer --> VikFiles

    SyncContainer -->|Bind mount| Documents

    classDef host fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef storage fill:#dbeafe,stroke:#2563eb,color:#172554
    classDef volume fill:#ede9fe,stroke:#7c3aed,color:#3b0764
    classDef container fill:#fef3c7,stroke:#d97706,color:#78350f

    class Host host
    class Compose,NavData,VikDB,VikFiles,AppData,Uploads,Database,Music,Documents storage
    class Valkey,ModelCache volume
    class ImmichServer,ImmichDB,ImmichRedis,ImmichML,NavContainer,VikContainer,SyncContainer container
```

## 3. Storage Design

### Application-Specific Storage

Application deployment files and application-specific data are primarily maintained under `/srv/docker`, organized by application or Compose project.

This includes application databases, configuration data, and other persistent files.

### Immich Storage

Immich uses host bind mounts for media uploads and PostgreSQL database data. Their host locations are configured through the `UPLOAD_LOCATION` and `DB_DATA_LOCATION` environment variables.

Immich also uses Docker-managed named volumes for Valkey data and the machine-learning model cache.

### Shared Media and Documents

The `/srv/media` directory provides shared storage for media and documents.

Examples include:

- `/srv/media/music`, mounted read-only by Navidrome.
- Shared document directories accessed through Syncthing.

### Docker Volumes

Named Docker volumes are used where application data benefits from Docker-managed persistent storage.

Immich uses named volumes for:

- Valkey data.
- Machine-learning model cache.

Other application data is maintained through bind mounts or additional volume configurations.

### Persistent Storage and Container Filesystems

All currently deployed containers use read-only root filesystems. Writable application data is provided through explicitly mounted storage locations, while temporary writable directories are provided through tmpfs mounts.

This separates persistent application data from the container's root filesystem and allows data to remain available across container recreation.

## 4. Storage Considerations

The homelab currently uses local persistent storage on the Fedora Server host. A formal backup and recovery system has not yet been implemented.

Persistent storage and container volume configurations should not be interpreted as backups. Data remains dependent on the availability and integrity of the underlying host storage.
