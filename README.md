# Mountain Rescue Platform

A comprehensive field operations tool for Salvamont România.

## Structure

This is a monorepo containing the following applications:

- **apps/api**: NestJS Backend API (Node.js)
- **apps/web-admin**: React Admin Dashboard (Vite + React)
- **apps/mobile**: *Pending initialization (requires Flutter)*

## Getting Started

### Prerequisites

- Node.js (v18+)
- Postgres + PostGIS (via Docker)
- MinIO (via Docker)
- Redis (via Docker)

### Installation

1. Install dependencies:
   ```bash
   npm install
   ```

2. Start the infrastructure:
   ```bash
   docker-compose up -d
   ```

3. Run the applications:
   - **API**: `npm run dev:api` (or `cd apps/api && npm run start:dev`)
   - **Web Admin**: `npm run dev:web` (or `cd apps/web-admin && npm run dev`)

## Documentation

See [BLUEPRINT.md](./BLUEPRINT.md) for architectural details.
