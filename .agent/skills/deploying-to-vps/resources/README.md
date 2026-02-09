# VPS Deployment Resources

This directory contains additional resources and templates for VPS deployment.

## VPS Server Information

- **IP Address**: 31.97.125.28
- **SSH Access**: `ssh root@31.97.125.28`
- **OS**: Ubuntu 24.04 LTS
- **Docker Version**: Docker with Compose plugin

## Network Configuration

### Traefik Network
All services should connect to the shared Traefik network for SSL/TLS and routing:
```yaml
networks:
  traefik-network:
    external: true
    name: root_default
```

### Port Allocation Map

| Port  | Service                    | Status    |
|-------|----------------------------|-----------|
| 80    | Traefik (HTTP)             | In Use    |
| 443   | Traefik (HTTPS)            | In Use    |
| 3000  | Portfolio Frontend         | In Use    |
| 5000  | Validator API              | In Use    |
| 5678  | n8n (localhost)            | In Use    |
| 8002  | Portfolio Backend          | In Use    |
| 8081  | Peppol Validator           | In Use    |
| 9000  | Peppol Management          | In Use    |
| 27018 | MongoDB (Portfolio)        | In Use    |

## Domain Configuration

Current domains/subdomains:
- `n8n.srv923194.hstgr.cloud` → n8n automation
- `adrianpop.tech` → Portfolio frontend
- `www.adrianpop.tech` → Portfolio frontend

## SSL/TLS Certificates

Traefik automatically provisions and renews Let's Encrypt certificates for all services with proper labels.

### Required Labels for SSL
```yaml
labels:
  - "traefik.http.routers.myapp.tls=true"
  - "traefik.http.routers.myapp.tls.certresolver=mytlschallenge"
```

## Health Check Endpoints

Applications should implement health check endpoints for monitoring:
- `/health` - Basic liveness check
- `/ready` - Readiness check (includes dependency checks)

Example health check response:
```json
{
  "status": "ok",
  "service": "myapp",
  "timestamp": "2026-02-02T13:55:16.456725Z"
}
```

## Backup Recommendations

### Docker Volumes
Important data volumes should be backed up regularly:
```bash
# List volumes
docker volume ls

# Backup a volume
docker run --rm -v volume_name:/data -v $(pwd):/backup alpine tar czf /backup/volume_backup.tar.gz /data
```

### Database Backups
For MongoDB:
```bash
docker exec mongodb mongodump --out /backup
```

For PostgreSQL:
```bash
docker exec postgres pg_dump -U user dbname > backup.sql
```

## Monitoring

### Container Stats
```bash
docker stats
```

### Disk Usage
```bash
df -h
docker system df
```

### Logs
```bash
# All containers
docker compose logs -f

# Specific service
docker compose logs -f service_name

# Last N lines
docker compose logs --tail 100
```

## Troubleshooting Quick Reference

### Issue: Cannot connect to database
- Check if database container is healthy: `docker ps`
- Verify connection string in `.env`
- Check database logs: `docker compose logs db`

### Issue: Certificate errors
- Verify DNS points to VPS IP
- Check Traefik logs: `docker logs root-traefik-1`
- Ensure ports 80/443 are accessible

### Issue: Container keeps restarting
- Check logs: `docker compose logs`
- Verify environment variables
- Check if ports are already in use
- Inspect health check configuration

## Security Best Practices

1. Use strong passwords in `.env` files
2. Never commit `.env` files to version control
3. Keep Docker and Ubuntu updated
4. Implement rate limiting in Traefik
5. Use firewall rules (UFW) for additional security
6. Regularly audit exposed ports
7. Enable 2FA for critical services
8. Rotate credentials periodically
