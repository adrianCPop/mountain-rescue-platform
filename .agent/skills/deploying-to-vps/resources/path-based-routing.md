# Path-Based Routing Configuration Guide

## Overview
This guide explains how to deploy applications under path-based routing on `adrianpop.tech`, making them accessible at `adrianpop.tech/<app-name>` instead of separate subdomains.

## Path-Based vs Host-Based Routing

### Host-Based Routing (Current Default)
- Each app gets its own subdomain
- Example: `myapp.example.com`, `api.example.com`
- Pros: Cleaner URLs, easier app configuration, independent SSL certs
- Cons: Requires DNS configuration for each app

### Path-Based Routing (New)
- Multiple apps share one domain under different paths
- Example: `adrianpop.tech/myapp`, `adrianpop.tech/api`
- Pros: Single domain, no DNS changes needed, easier for related services
- Cons: Apps must handle base path correctly, potential routing conflicts

## Configuration Steps

### 1. Docker Compose Configuration

Use the example: [docker-compose-path-based.yml](file:///Users/adrianpop/SkillsGenerator/.agent/skills/deploying-to-vps/examples/docker-compose-path-based.yml)

Key Traefik labels for path-based routing:

```yaml
labels:
  # Match requests to adrianpop.tech/myapp
  - "traefik.http.routers.myapp.rule=Host(`adrianpop.tech`) && PathPrefix(`/myapp`)"
  
  # Strip /myapp prefix before forwarding to container
  - "traefik.http.middlewares.myapp-stripprefix.stripprefix.prefixes=/myapp"
  - "traefik.http.routers.myapp.middlewares=myapp-stripprefix"
```

### 2. Application Configuration

Your application needs to be aware of its base path:

#### Option A: Strip Prefix (Recommended)
Use Traefik's `stripprefix` middleware so your app doesn't need to know about the path:
- User visits: `adrianpop.tech/myapp/api/users`
- App receives: `/api/users`
- No app changes needed!

```yaml
- "traefik.http.middlewares.myapp-stripprefix.stripprefix.prefixes=/myapp"
- "traefik.http.routers.myapp.middlewares=myapp-stripprefix"
```

#### Option B: Keep Prefix
If your app needs to know its base path (for generating links, etc.):
- Don't use stripprefix middleware
- Configure app with `BASE_PATH=/myapp`
- App must handle all routes under `/myapp`

```yaml
environment:
  BASE_PATH: /myapp
```

### 3. Deployment Example

```bash
# 1. Copy the path-based template
cp .agent/skills/deploying-to-vps/examples/docker-compose-path-based.yml my-app/docker-compose.yml

# 2. Customize the configuration
cd my-app
nano docker-compose.yml
# Change:
# - Service name: myapp -> your-app-name
# - Path prefix: /myapp -> /your-app-name
# - Middleware name: myapp-stripprefix -> your-app-name-stripprefix
# - Router names: myapp -> your-app-name

# 3. Deploy
docker compose up -d

# 4. Test
curl https://adrianpop.tech/your-app-name
```

### 4. Example Configuration

For an app accessible at `adrianpop.tech/api`:

```yaml
services:
  api:
    image: my-api:latest
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.api.rule=Host(`adrianpop.tech`) && PathPrefix(`/api`)"
      - "traefik.http.routers.api.entrypoints=websecure"
      - "traefik.http.routers.api.tls=true"
      - "traefik.http.routers.api.tls.certresolver=mytlschallenge"
      - "traefik.http.middlewares.api-stripprefix.stripprefix.prefixes=/api"
      - "traefik.http.routers.api.middlewares=api-stripprefix"
      - "traefik.http.services.api.loadbalancer.server.port=8080"
    networks:
      - traefik-network
```

## Important Considerations

### 1. Root Path Conflict
The portfolio frontend is already at `adrianpop.tech/` (root). New apps must use sub-paths like `/api`, `/app1`, etc.

To avoid conflicts:
- Portfolio frontend: `adrianpop.tech/` (no prefix check, catch-all)
- New apps: `adrianpop.tech/api`, `adrianpop.tech/dashboard`, etc.

### 2. Static Assets
If your app serves static assets (CSS, JS, images), ensure:
- Asset paths are relative, OR
- Use stripprefix middleware, OR  
- Configure app to serve assets from correct base path

### 3. API Endpoints
For APIs, stripprefix is usually best:
```yaml
# User calls: adrianpop.tech/api/v1/users
# API receives: /v1/users
- "traefik.http.middlewares.api-stripprefix.stripprefix.prefixes=/api"
```

### 4. Priority Rules
If multiple apps could match a request, Traefik uses priority:
- More specific paths have higher priority
- `/api/v1` has higher priority than `/api`
- Manually set priority if needed:
  ```yaml
  - "traefik.http.routers.myapp.priority=100"
  ```

## Multiple Apps Example

Deploy multiple apps under one domain:

```yaml
# App 1: adrianpop.tech/dashboard
services:
  dashboard:
    labels:
      - "traefik.http.routers.dashboard.rule=Host(`adrianpop.tech`) && PathPrefix(`/dashboard`)"
      - "traefik.http.middlewares.dashboard-strip.stripprefix.prefixes=/dashboard"
      - "traefik.http.routers.dashboard.middlewares=dashboard-strip"

# App 2: adrianpop.tech/api
  api:
    labels:
      - "traefik.http.routers.api.rule=Host(`adrianpop.tech`) && PathPrefix(`/api`)"
      - "traefik.http.middlewares.api-strip.stripprefix.prefixes=/api"
      - "traefik.http.routers.api.middlewares=api-strip"

# App 3: adrianpop.tech/admin
  admin:
    labels:
      - "traefik.http.routers.admin.rule=Host(`adrianpop.tech`) && PathPrefix(`/admin`)"
      - "traefik.http.middlewares.admin-strip.stripprefix.prefixes=/admin"
      - "traefik.http.routers.admin.middlewares=admin-strip"
```

## Testing

```bash
# Test your new app
curl https://adrianpop.tech/myapp

# Check Traefik routing
ssh root@31.97.125.28
docker logs root-traefik-1 --tail 50

# Verify container receives correct path
docker logs your-app-container --tail 50
```

## Troubleshooting

### 404 Not Found
- Check Traefik labels are correct
- Verify app is connected to `root_default` network
- Check if path conflicts with existing routes
- Test with `docker logs root-traefik-1`

### CSS/JS Not Loading
- Use stripprefix middleware
- Make asset paths relative in your app
- Or configure app's BASE_PATH

### App Receives Wrong Path
- If you want app to receive `/` instead of `/myapp`, use stripprefix
- If app needs to know base path, remove stripprefix and configure BASE_PATH

## Quick Start Template

1. Copy template:
```bash
cp .agent/skills/deploying-to-vps/examples/docker-compose-path-based.yml myapp/
```

2. Replace these values:
- `myapp` → your app name (throughout file)
- `/myapp` → your desired path
- `8080` → your app's port

3. Deploy:
```bash
cd myapp
docker compose up -d
```

4. Access at: `https://adrianpop.tech/myapp`

## Best Practices

1. **Use descriptive paths**: `/api`, `/dashboard`, `/admin` instead of `/app1`, `/app2`
2. **Strip prefix when possible**: Easier for apps that don't need to know their base path
3. **Test locally first**: Verify app works with path prefix before deploying
4. **Monitor Traefik logs**: Helps debug routing issues
5. **Document each app's path**: Keep track of which paths are in use

## Example Apps by Path

Current recommended path structure:
- `/` - Portfolio frontend (existing)
- `/api` - Backend API services
- `/admin` - Admin dashboard
- `/docs` - Documentation site
- `/tools` - Utility applications
- `/apps/*` - User-facing applications
