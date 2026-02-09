---
name: deploying-to-vps
description: Deploy applications to VPS using Docker Compose with Traefik reverse proxy and SSL/TLS certificates from Let's Encrypt
---

# VPS Deployment Skill

This skill enables deployment of applications to the VPS server at `31.97.125.28` using Docker, Docker Compose, and Traefik as a reverse proxy.

## VPS Infrastructure

### Current Setup
- **OS**: Ubuntu 24.04 LTS (Linux kernel 6.8.0-83-generic)
- **Container Runtime**: Docker with Docker Compose (plugin version)
- **Reverse Proxy**: Traefik v2 with automatic Let's Encrypt SSL/TLS certificates
- **Access**: SSH as root (`ssh root@31.97.125.28`)

### Running Applications
1. **n8n Automation** - Running on `n8n.srv923194.hstgr.cloud` (port 5678)
2. **Portfolio Frontend** - Running on `adrianpop.tech` (port 3000)
3. **Portfolio Backend** - FastAPI on port 8002 with MongoDB on port 27018
4. **E-Invoice Validator** - Peppol validator (port 8081) + API (port 5000)

### Directory Structure
```
/root/
├── docker-compose.yml          # Main compose file (Traefik + n8n)
├── .env                        # Environment variables for main services
├── APT/adrian-pop-consultant/  # Portfolio application
│   ├── docker-compose.yml
│   ├── .env
│   ├── backend/
│   └── frontend/
├── oxalis-validator/           # E-invoice validator
│   └── docker-compose.yml
└── tcm-system/TCM/             # TCM system
    └── docker-compose.yml
```

## Deployment Workflows

### 1. Pre-Deployment Checklist
Before deploying any application:
- [ ] Ensure application has a `Dockerfile` or uses a public image
- [ ] Create a `docker-compose.yml` file
- [ ] Configure environment variables in `.env` file
- [ ] Determine required ports and check for conflicts
- [ ] Plan domain/subdomain configuration for Traefik
- [ ] Test build locally if possible

### 2. Deploy a New Application

#### Step 1: Connect to VPS
```bash
ssh root@31.97.125.28
```

#### Step 2: Create Application Directory
```bash
cd /root
mkdir -p my-app
cd my-app
```

#### Step 3: Upload Application Files
Transfer your application files to the VPS:
```bash
# From your local machine
scp -r ./my-app/* root@31.97.125.28:/root/my-app/
```

Or clone from Git:
```bash
# On VPS
git clone https://github.com/username/my-app.git
cd my-app
```

#### Step 4: Create docker-compose.yml
Create a `docker-compose.yml` file with Traefik labels for SSL/TLS:

```yaml
version: "3.9"

services:
  my-app:
    build: .
    # or use: image: my-app:latest
    restart: unless-stopped
    ports:
      - "8080:8080"  # Internal port mapping
    environment:
      - NODE_ENV=production
    labels:
      # Enable Traefik
      - "traefik.enable=true"
      # HTTP Router (redirects to HTTPS)
      - "traefik.http.routers.myapp-http.rule=Host(`myapp.com`)"
      - "traefik.http.routers.myapp-http.entrypoints=web"
      # HTTPS Router
      - "traefik.http.routers.myapp.rule=Host(`myapp.com`)"
      - "traefik.http.routers.myapp.entrypoints=websecure"
      - "traefik.http.routers.myapp.tls=true"
      - "traefik.http.routers.myapp.tls.certresolver=mytlschallenge"
      # Service port
      - "traefik.http.services.myapp.loadbalancer.server.port=8080"
    networks:
      - traefik-network

networks:
  traefik-network:
    external: true
    name: root_default  # Connect to Traefik's network
```

#### Step 5: Create .env File (if needed)
```bash
cat > .env << 'EOF'
APP_PORT=8080
DATABASE_URL=postgresql://user:pass@db:5432/mydb
EOF
```

#### Step 6: Build and Deploy
```bash
# Build the image
docker compose build

# Start the service
docker compose up -d

# Check logs
docker compose logs -f
```

#### Step 7: Verify Deployment
```bash
# Check container status
docker ps

# Test health endpoint
curl http://localhost:8080/health

# Test via domain (after DNS is configured)
curl https://myapp.com
```

### 3. Update an Existing Application

#### Option A: Update Code Only (No Dependencies Changed)
```bash
cd /root/my-app
git pull  # Or upload new files via scp
docker compose restart
```

#### Option B: Full Rebuild (Dependencies Changed)
```bash
cd /root/my-app
git pull  # Or upload new files
docker compose down
docker compose build --no-cache
docker compose up -d
```

#### Option C: Zero-Downtime Update with New Container
```bash
cd /root/my-app
git pull
docker compose build
docker compose up -d --force-recreate --no-deps my-app
```

### 4. Rollback Procedures

#### Quick Rollback (Restart Previous Container)
```bash
cd /root/my-app
docker compose down
git checkout <previous-commit-hash>
docker compose up -d
```

#### Full Rollback with Image Tag
```bash
# List available image tags
docker images | grep my-app

# Update docker-compose.yml to use previous tag
docker compose down
# Edit docker-compose.yml to change image tag
docker compose up -d
```

### 5. Managing Environment Variables

#### Update Environment Variables
```bash
cd /root/my-app
# Edit .env file
nano .env

# Restart to apply changes
docker compose down
docker compose up -d
```

> **Important**: The `docker compose restart` command does NOT reload environment variables from `.env`. You must use `down` then `up -d`.

### 6. Port Management

#### Check Used Ports
```bash
# Check which ports are in use
docker ps --format "table {{.Names}}\t{{.Ports}}"

# Check if a specific port is in use
lsof -i :8080
```

#### Common Port Allocations
- 80, 443: Traefik (HTTP/HTTPS)
- 3000: Portfolio Frontend
- 5000: Validator API
- 5678: n8n (localhost only)
- 8002: Portfolio Backend
- 8081: Peppol Validator
- 9000: Peppol Management
- 27018: MongoDB

### 7. Traefik Integration

The main Traefik instance runs in `/root/docker-compose.yml` and provides:
- Automatic HTTP → HTTPS redirect
- Let's Encrypt SSL/TLS certificates
- Reverse proxy for all services

#### Traefik Network
Services must connect to Traefik's network to be accessible:
```yaml
networks:
  traefik-network:
    external: true
    name: root_default
```

#### SSL Configuration
Traefik labels required for SSL:
```yaml
labels:
  - "traefik.http.routers.myapp.tls=true"
  - "traefik.http.routers.myapp.tls.certresolver=mytlschallenge"
```

### 7a. Path-Based Routing (adrianpop.tech/<app>)

Deploy apps under `adrianpop.tech/<app-name>` instead of separate subdomains.

#### Quick Example
```yaml
services:
  myapp:
    image: myapp:latest
    labels:
      - "traefik.enable=true"
      # Route: adrianpop.tech/myapp
      - "traefik.http.routers.myapp.rule=Host(`adrianpop.tech`) && PathPrefix(`/myapp`)"
      - "traefik.http.routers.myapp.entrypoints=websecure"
      - "traefik.http.routers.myapp.tls=true"
      - "traefik.http.routers.myapp.tls.certresolver=mytlschallenge"
      # Strip /myapp prefix before forwarding
      - "traefik.http.middlewares.myapp-strip.stripprefix.prefixes=/myapp"
      - "traefik.http.routers.myapp.middlewares=myapp-strip"
      - "traefik.http.services.myapp.loadbalancer.server.port=8080"
    networks:
      - traefik-network
```

**Key Points:**
- User visits: `adrianpop.tech/myapp/api/users`
- App receives: `/api/users` (prefix stripped)
- No app code changes needed!

See [resources/path-based-routing.md](resources/path-based-routing.md) for detailed guide.

### 8. Database Services

#### MongoDB Example
```yaml
services:
  mongodb:
    image: mongo:7.0
    restart: unless-stopped
    ports:
      - "27017:27017"
    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: ${MONGO_PASSWORD}
    volumes:
      - mongo_data:/data/db
    healthcheck:
      test: ["CMD-SHELL", "mongosh --quiet --eval 'db.runCommand({ ping: 1 }).ok' || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 6

volumes:
  mongo_data:
```

### 9. Monitoring and Debugging

#### View Container Logs
```bash
# View logs (last 50 lines)
docker compose logs --tail 50

# Follow logs in real-time
docker compose logs -f

# Logs for specific service
docker compose logs -f my-app
```

#### Check Container Health
```bash
# View all containers
docker ps

# Check specific container health
docker inspect my-app | grep -A 10 "Health"
```

#### Execute Commands in Container
```bash
# Open shell in running container
docker exec -it my-app sh

# Run one-off command
docker exec my-app ls -la
```

### 10. Cleanup and Maintenance

#### Remove Unused Resources
```bash
# Remove stopped containers
docker container prune

# Remove unused images
docker image prune -a

# Remove unused volumes
docker volume prune

# Remove everything unused
docker system prune -a
```

#### Disk Space Check
```bash
# Check disk usage
df -h

# Check Docker disk usage
docker system df
```

## Best Practices

1. **Always use `.env` files** for sensitive data (passwords, API keys)
2. **Use health checks** in docker-compose.yml to ensure container health
3. **Tag your images** with version numbers for easier rollback
4. **Test locally first** before deploying to VPS
5. **Check logs immediately** after deployment to catch errors early
6. **Use `unless-stopped` restart policy** for production services
7. **Connect to Traefik network** for automatic SSL/TLS and routing
8. **Backup data volumes** regularly (especially databases)
9. **Document port usage** to avoid conflicts
10. **Use `docker compose down` then `up -d`** when changing environment variables

## Common Issues and Solutions

### Issue: Container Won't Start
**Solution**: Check logs with `docker compose logs` and verify:
- Environment variables are loaded correctly
- Required ports are not in use
- Dependencies (like databases) are healthy
- Image built successfully

### Issue: Application Not Accessible via Domain
**Solution**: Verify:
- DNS points to VPS IP (31.97.125.28)
- Traefik labels are correct in docker-compose.yml
- Container is connected to `root_default` network
- Firewall allows traffic on ports 80/443

### Issue: Environment Variables Not Applied
**Solution**: Remember restart doesn't reload .env:
```bash
docker compose down
docker compose up -d
```

### Issue: Git Merge Conflicts in Deployed Code
**Solution**: Fix conflicts before building:
```bash
git status
# Edit files to resolve conflicts
git add .
git commit -m "Resolved merge conflicts"
docker compose build
docker compose up -d
```

## Security Notes

- SSH access is currently root-only
- Let's Encrypt certificates auto-renew via Traefik
- Sensitive data should always be in `.env` files (not committed to Git)
- MongoDB exposed on port 27018 - ensure authentication is enabled
- Consider implementing UFW firewall rules for additional security

## Quick Reference Commands

```bash
# Deploy new app
cd /root/my-app && docker compose up -d

# Update app
cd /root/my-app && git pull && docker compose up -d --force-recreate

# Restart app
cd /root/my-app && docker compose restart

# View logs
docker compose logs -f

# Stop app
docker compose down

# Check all running containers
docker ps

# Check container health
docker ps --format "table {{.Names}}\t{{.Status}}"
```

## Resources

### Documentation
- Docker Compose: https://docs.docker.com/compose/
- Traefik: https://doc.traefik.io/traefik/
- Let's Encrypt: https://letsencrypt.org/

### Skill Resources
- [Path-Based Routing Guide](resources/path-based-routing.md) - Deploy apps under adrianpop.tech/<app>
- [VPS Information](resources/README.md) - Port map, domains, troubleshooting
- [Example Configs](examples/) - docker-compose templates
- [Helper Scripts](scripts/) - Deployment automation tools

For additional examples and scripts, see the `examples/` and `scripts/` directories in this skill folder.
