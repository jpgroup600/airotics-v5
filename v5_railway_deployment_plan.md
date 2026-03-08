# V5 Multi-Service Architecture (MSA) Deployment Plan on Railway

## 1. Architectural Overview
The V5 architecture consists of a public-facing API Controller acting as a gateway/orchestrator, coordinating workloads across three independent execution engines running Node.js/TypeScript, Python, and Rust.

**Services:**
1. **Middle Controller API** (Gateway/Orchestrator) - *Public*
2. **Node.js/TS Engine** - *Private*
3. **Python Engine** - *Private*
4. **Rust Engine** - *Private*

## 2. Deployment Strategy: Monorepo with Native Railway Services
While Docker Compose is an option, the recommended approach for Railway is a **Monorepo** utilizing Railway's native multi-service deployment model. This ensures each engine scales independently, gets its own isolated build process, and provides granular metrics.

### Repository Structure
```text
v5-monorepo/
├── controller-api/       # Middle Controller API (Node.js/Go)
│   ├── Dockerfile (Optional)
│   └── package.json
├── engine-node/          # Node.js/TypeScript Engine
│   └── package.json
├── engine-python/        # Python Engine
│   └── requirements.txt
├── engine-rust/          # Rust Engine
│   └── Cargo.toml
└── railway.json          # Root configuration for Railway deployments
```

### Build Tools & Environments
By pointing four distinct Railway services to the same GitHub repository, we can configure each service to target a specific `rootDirectory`:

*   **Builder:** Railway uses [Nixpacks](https://nixpacks.com/docs) by default, which natively understands Node.js, Python, and Rust. No Dockerfile is strictly necessary unless you have complex system dependencies (like C-bindings for Python or specific Rust toolchains).
*   **Root Directories:** In the Railway Dashboard (or via CLI), configure the **Root Directory** setting for each service to point to its respective folder (e.g., `/controller-api`, `/engine-rust`).

## 3. Networking and Interconnectivity (Private Network)
To secure the engines, only the Middle Controller should be exposed to the public internet. The engines will communicate exclusively over Railway's **Private Network**.

### Configuration
1. **Public Domain:** Attach a custom domain (or Railway-provided `.up.railway.app` domain) **only** to the Middle Controller API service.
2. **Internal Domains:** Railway automatically assigns a `.railway.internal` domain to every service in a project.

### Internal Routing
The Middle Controller will address the engines using the following formats:
*   Node.js Engine: `http://engine-node.railway.internal:${PORT}`
*   Python Engine: `http://engine-python.railway.internal:${PORT}`
*   Rust Engine:   `http://engine-rust.railway.internal:${PORT}`

*(Note: The `PORT` is automatically injected by Railway into each service, defaulting to 3000 or the lowest exposed port, but can be overridden in the service settings).*

## 4. Configuration Management (railway.json)
Railway allows a `railway.json` file in the root to define multi-service setups. However, since we are deploying multiple services from the same repo, it is often easiest to manage them via the Railway Dashboard using **Shared Variables** and **Service-Specific Variables**.

To manage configurations programmatically, you can define your services in `railway.json` (if using Railway CLI) or a `docker-compose.yml` (if using the Compose import feature). 

### Example docker-compose.yml (Alternative Approach)
If you prefer Infrastructure as Code (IaC) to initialize the project, Railway can read a `docker-compose.yml`:

```yaml
version: '3.8'
services:
  controller-api:
    build: ./controller-api
    restart: always
    ports:
      - "8080:8080"
  
  engine-node:
    build: ./engine-node
    restart: always
  
  engine-python:
    build: ./engine-python
    restart: always

  engine-rust:
    build: ./engine-rust
    restart: always
```
*When importing this Compose file, Railway automatically creates the 4 services, assigning them the correct internal domains based on the service names.*

## 5. CI/CD and Scalability
*   **Deploy Triggers:** Configure **Watch Paths** in Railway for each service. For instance, `engine-rust` should only rebuild when files in `/engine-rust/` change, drastically reducing build times and saving CI resources.
*   **Independent Scaling:** The Python engine (if doing heavy data processing) can be scaled to higher CPU/RAM tiers independently of the lightweight Middle Controller.

## Summary Checklist for Deployment
- [ ] Initialize the monorepo structure with folders for the 4 services.
- [ ] Connect the repo to Railway and provision 4 separate empty services.
- [ ] Configure `Root Directory` and `Watch Paths` for each service.
- [ ] Remove public domains from the three engines.
- [ ] Set up Shared Environment Variables for global secrets (e.g., DB credentials).
- [ ] Pass the `.railway.internal` URLs to the Controller API via service-specific environment variables.
- [ ] Deploy and verify internal pingability.