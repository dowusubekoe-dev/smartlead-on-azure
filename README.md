# SmartLead on Azure

I am deploying SmartLead, my lead capture and follow-up app, to Azure
Container Apps with Terraform. This repo is the deployment: the
Terraform, the pipeline, and the evidence. The application code lives
in its own repo (crewsite-smartlead, private). This deployment is
Week 2 of my Cloud Engineer 30-day program; the day-by-day journal
for the program, including this week, is in
[cloud-engineer-30-day-program](https://github.com/dowusubekoe-dev/cloud-engineer-30-day-program).

SmartLead's real data stays local. Azure gets seed and test data only.

## Architecture

This is the target I am building to in Week 2. The diagram source is
[docs/architecture.mmd](docs/architecture.mmd) (Mermaid), and
[docs/architecture.json](docs/architecture.json) is the same diagram
converted for Diagram Studio. The design document and the ADRs live
in docs/ alongside them.

```mermaid
graph TD
    %% External
    User["👤 User<br/>(Browser / API Client)"] --> DNS["🌐 Azure DNS<br/>(smartlead.app)"]
    DNS --> FrontDoor["🛡️ Azure Front Door<br/>(WAF, TLS termination)"]

    %% Network
    subgraph VNet["🌐 VNet: 10.30.0.0/16 (eastus2)"]
        direction TB

        subgraph InfraSubnet["📦 Infra Subnet<br/>10.30.0.0/23 (delegated)"]
            ContainerAppsEnv["☁️ Container Apps Environment"]
            ContainerAppsEnv --> SmartLeadApp["🚀 SmartLead App<br/>(Container Apps)"]
        end

        subgraph DataSubnet["🗄️ Data Subnet<br/>10.30.8.0/24"]
            PG["🐘 PostgreSQL Flexible Server<br/>(Private Endpoint)"]
            Redis["🔴 Azure Cache for Redis<br/>(Private Endpoint)"]
        end

        subgraph EndpointsSubnet["🔌 Endpoints Subnet<br/>10.30.4.0/24"]
            PGPrivate["🔒 PostgreSQL Private Endpoint"]
            RedisPrivate["🔒 Redis Private Endpoint"]
            KVPrivate["🔒 Key Vault Private Endpoint"]
            ACRPrivate["🔒 ACR Private Endpoint"]
        end

        AppGW["🔀 Application Gateway<br/>(optional, Day 13)"]
    end

    %% Connections
    FrontDoor -.->|Private Link| AppGW
    FrontDoor -->|HTTPS| ContainerAppsEnv
    SmartLeadApp -->|Managed Identity| KV["🔐 Azure Key Vault"]
    SmartLeadApp -->|Managed Identity| ACR["📦 Azure Container Registry"]
    SmartLeadApp -->|Private Endpoint| PG
    SmartLeadApp -->|Private Endpoint| Redis

    %% Platform Services (outside VNet, accessed via Private Endpoints)
    KV -.->|Private Endpoint| EndpointsSubnet
    ACR -.->|Private Endpoint| EndpointsSubnet

    %% CI/CD
    GitHub["🐙 GitHub Actions<br/>(OIDC Federation)"] -->|Deploy| ContainerAppsEnv
    GitHub -->|Build & Push| ACR

    %% Monitoring
    SmartLeadApp -->|Metrics/Logs| Monitor["📊 Azure Monitor<br/>(Log Analytics)"]

    %% Styling
    classDef external fill:#e1f5fe,stroke:#01579b;
    classDef network fill:#f3e5f5,stroke:#4a148c;
    classDef app fill:#e8f5e9,stroke:#1b5e20;
    classDef data fill:#fff3e0,stroke:#e65100;
    classDef platform fill:#fce4ec,stroke:#880e4f;
    classDef cicd fill:#ede7f6,stroke:#311b92;
    classDef monitor fill:#f1f8e9,stroke:#33691e;

    class User,DNS,FrontDoor external;
    class VNet,InfraSubnet,DataSubnet,EndpointsSubnet network;
    class ContainerAppsEnv,SmartLeadApp app;
    class PG,Redis data;
    class KV,ACR platform;
    class GitHub cicd;
    class Monitor monitor;
```

## Where the week stands

- **Day 8 (complete 2026-11-27, except my drill recording):**
  Terraform on Azure with remote state. The azurerm backend is live
  in Azure Storage (resource group rg-smartlead, eastus2,
  Standard_LRS, TLS 1.2 minimum), `terraform init` succeeds against
  it, and `terraform plan` is verified empty. A $10/mo budget guard
  was verified on the subscription before anything was built. The
  day's notes and the portal capture record are in notes.md and
  screenshots.md.
- **Day 9 (planned):** the network in Terraform first: VNet, the
  delegated Container Apps subnet, an endpoints subnet, NSGs, and the
  Private DNS groundwork for PostgreSQL.
- **Day 10 (planned):** SmartLead running on Container Apps, image in
  Azure Container Registry, pulled by managed identity.
- **Day 11 (done, 2026-12-03):** secrets in Key Vault (kv-derek-smartlead,
  RBAC on), read by the app's user-assigned identity (Key Vault Secrets
  User), plus one Azure Policy assignment (built-in "Network interfaces
  should not have public IPs", Deny) on rg-smartlead. See notes.md Day 11
  and docs/secrets-handling.md.
- **Day 12 (planned):** PostgreSQL Flexible Server and Redis replace
  the local SQLite data layer, with deliberate connection pool
  settings and a cache-aside read path.
- **Day 13 (planned):** GitHub Actions deployment with OIDC
  federated login (no stored Azure password) and HTTP scale rules.
- **Day 14 (planned):** load test with Locust, one measured fix, and
  Scaling Write-Up v1: what broke, what I changed, what the numbers
  did.

## Layout

- `terraform/` — the azurerm code, starting with `backend.tf`
  (remote state in Azure Storage, key `smartlead.tfstate`).
- `notes.md` — my working notes per day, facts as verified live.
- `screenshots.md` — the console evidence list per day; captures land
  in `screenshots/`.
- Drill scripts (`drill-script-dayN.md`) — my spoken drills, word for word. Kept locally only; not published in this repo.
- `docs/` — the target architecture: the design document, the
  ADRs, and the diagram as Mermaid source and Diagram Studio JSON.
