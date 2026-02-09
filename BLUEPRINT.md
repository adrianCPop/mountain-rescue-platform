# Mountain Rescue Platform: Solution Blueprint

## 1. Solution Summary
This platform is a comprehensive, offline-first field operations tool for Salvamont România. It empowers rescuers to collect high-fidelity trail data, manage assets, and coordinate efforts in harsh environments without reliable connectivity. The system ensures zero data loss through a robust Transactional Outbox pattern and delivers premium, high-performance UI experiences via Flutter (Mobile) and React/MapLibre (Web). The backend leverages the geospatial power of PostGIS to manage trails, POIs, and automated map generation.

## 2. Chosen Stack + Rationale

### Mobile: Flutter
- **Rationale**: Selected for **Requirement #4 (Premium UI)**. Flutter's Skia/Impeller rendering engine guarantees 60fps animations (pulse recording, map transitions) regardless of device load, which is harder to guarantee with React Native's bridge.
- **Offline**: Uses `drift` (SQLite abstraction) for a type-safe, transactional local database.
- **Background**: `flutter_background_geolocation` capabilities for battery-efficient tracking.

### Backend: NestJS (Node.js)
- **Rationale**: Strict TypeScript architecture mirrors the complexity of the domain. Shared DTOs with the Frontend. Excellent ecosystem for microservices (Map Generation workers).
- **Database**: **PostgreSQL 16 + PostGIS 3**. The only viable choice for serious GIS (spatial indexes, complex geometry operations).
- **Storage**: **MinIO** (S3 Compatible). Self-hostable, standard API.

### Web Admin: React + MapLibre GL JS
- **Rationale**: MapLibre provides the fastest vector tile rendering for the "Flashy" map-centric admin. React offers the best component ecosystem for complex dashboards.

### Map Generation: Node.js + Puppeteer + MapLibre
- **Rationale**: Ensures 1:1 visual fidelity between the Web Admin map and the generated PDF/PNG reports by using the same rendering engine in a headless browser.

## 3. UI/UX Design System (The "Stitch" Standard)

To meet the "Premium" requirement, we adopt a design system inspired by high-end outdoor apps (e.g., OnX, Strava, FATMAP) and "Glassmorphism" trends.

### 3.1 Mobile Design (Flutter)
- **Visual Identity**: High contrast, Dark Mode default (battery saving + night readability).
- **Color Palette**: 
  - Primary: `Safety Orange` (#FF5722) for critical actions (Record, Alert).
  - Secondary: `Alpine Slate` (#1E293B) for backgrounds.
  - Accent: `Neon Blue` (#00E5FF) for user location and active sync.
- **Typography**: `Inter` or `Manrope` (Google Fonts) - highly legible.
- **Interactions**:
  - **"Pulse" Recording Button**: A floating action button that breathes (scales up/down) when recording to give aliveness.
  - **Swipe-to-Action**: Trail list items swipe to delete/edit with haptic feedback.
  - **Hero Transitions**: Images expand from thumbnail to full screen seamlessly.
  - **Map Clustering**: Markers disperse with a spring animation when tapped.

### 3.2 Web Admin Design (React)
- **Layout**: "Command Center" aesthetic. Dark themed, sidebar navigation, map as the "desk".
- **Glassmorphism**: Floating panels (Layer Manager, Details) use `backdrop-filter: blur(12px)` and semi-transparent backgrounds to keep the map context visible.
- **Motion**:
  - **Fly-to**: Clicking a trail in the list smoothly flies the map camera to its bounds.
  - **Data Streaming**: Real-time sync logs fade in/out.
  - **Layer Transitions**: Smooth opacity fades when toggling satellite/terrain layers.

## 4. Architecture

```mermaid
graph TD
    subgraph "Field Unit (Mobile)"
        FlutterApp[Flutter App]
        LocalDB[(SQLite / Drift)]
        BgService[Background GPS Service]
        TileStore[Offline Map Tiles]
        
        BgService -->|Write Loc| LocalDB
        FlutterApp -->|Read/Write| LocalDB
        FlutterApp -->|Render| TileStore
    end

    subgraph "Cloud Infrastructure"
        LB[Load Balancer]
        API[NestJS API Gateway]
        Auth[Auth Service]
        Sync[Sync Engine]
        MapWorker[Map Gen Worker]
        
        LB --> API
        API --> Auth
        API --> Sync
        Sync -->|Write Ops| DB[(PostGIS)]
        Sync -->|Upload Media| S3[MinIO/S3]
        
        API -->|Queue Job| Redis
        MapWorker -->|Consume| Redis
        MapWorker -->|Fetch GeoJSON| DB
        MapWorker -->|Upload Artifact| S3
    end

    subgraph "Command Center (Web)"
        ReactAdmin[React Web Admin]
        ReactAdmin -->|REST/WSS| API
        ReactAdmin -->|Load Tiles| VectorTileServer
    end
```

## 5. Data Model (Schemas + Indexes)

### SQL Schema (Simplified)

```sql
-- Enable PostGIS
CREATE EXTENSION IF NOT EXISTS postgis;

-- Users & Roles
CREATE TYPE user_role AS ENUM ('admin', 'editor', 'reviewer', 'viewer');
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    full_name TEXT,
    role user_role DEFAULT 'viewer',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Trails (The Core Entity)
CREATE TYPE trail_status AS ENUM ('draft', 'review', 'published');
CREATE TABLE trails (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID REFERENCES users(id),
    name TEXT NOT NULL,
    status trail_status DEFAULT 'draft',
    
    -- Metadata
    difficulty TEXT,
    duration_minutes INT,
    length_meters FLOAT,
    ascent_meters FLOAT,
    descent_meters FLOAT,
    
    -- Geometry (2D LineString, SRID 4326)
    geom GEOMETRY(LINESTRING, 4326),
    
    -- Sync Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    version INT DEFAULT 1
);
CREATE INDEX idx_trails_geom ON trails USING GIST (geom);
CREATE INDEX idx_trails_author ON trails (author_id);

-- Track Points (Raw Data)
CREATE TABLE track_points (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trail_id UUID REFERENCES trails(id) ON DELETE CASCADE,
    timestamp TIMESTAMPTZ NOT NULL,
    lat DOUBLE PRECISION NOT NULL,
    lon DOUBLE PRECISION NOT NULL,
    alt DOUBLE PRECISION,
    accuracy DOUBLE PRECISION,
    speed DOUBLE PRECISION,
    battery_level FLOAT
);
CREATE INDEX idx_track_points_trail ON track_points (trail_id, timestamp);

-- POIs (Points of Interest)
CREATE TABLE pois (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trail_id UUID REFERENCES trails(id), -- Optional: POI can be independent
    author_id UUID REFERENCES users(id),
    name TEXT,
    description TEXT,
    type TEXT NOT NULL, -- 'water_source', 'danger', 'intersection'
    geom GEOMETRY(POINT, 4326) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_pois_geom ON pois USING GIST (geom);

-- Media Assets
CREATE TABLE media_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_id UUID NOT NULL, -- Polymorphic: Trail or POI ID
    entity_type TEXT NOT NULL, -- 'trail' or 'poi'
    type TEXT NOT NULL, -- 'photo', 'audio', 'note'
    s3_key TEXT NOT NULL,
    url TEXT NOT NULL, -- Signed or Public
    meta JSONB, -- EXIF, duration, codec
    geom GEOMETRY(POINT, 4326), -- Where photo was taken
    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

## 6. Offline & Sync Algorithm

### Philosophy: Mobile Authority (Event Sourcing lite)
The mobile device is the "Source of Truth" for data it creates until synced.

### 6.1 Local Storage (Mobile)
- **Schema**: Matches server schema 1:1 but with `is_synced` (bool) and `local_id` (uuid).
- **Outbox Table**:
    - `id`: Auto-inc
    - `operation`: 'CREATE', 'UPDATE', 'DELETE'
    - `entity_table`: 'trails'
    - `entity_id`: UUID
    - `payload`: JSON (Diff or Full Object)
    - `timestamp`: UTC

### 6.2 Sync Process
1.  **Online Check**: App detects connectivity.
2.  **Push (Upstream)**:
    -   Reader reads `Outbox` table.
    -   POST `/sync/push` with batch of operations.
    -   **Server**:
        -   Starts Transaction.
        -   Iterates operations.
        -   *Idempotency Check*: If `entity_id` + `version` match, apply.
        -   *Conflict Handling*:
            -   **LWW (Last Write Wins)** for metadata (name, desc).
            -   **Append** for TrackPoints/Media (always safe).
            -   **Manual Review** for Geometry edits on existing Published trails.
    -   Server returns `ACK` for successful ops, `ERROR` for rejects.
    -   Mobile deletes ACK'd items from Outbox.
3.  **Media Sync**:
    -   Independent queue.
    -   Verify file integrity (MD5).
    -   Upload to `/media/upload-url` (Presigned S3).
    -   On success, call `/media/confirm`.
4.  **Pull (Downstream)**:
    -   GET `/sync/pull?since=<last_timestamp>`.
    -   Server queries soft-deleted and updated rows > `since`.
    -   Mobile updates local DB.

### 6.3 Edge Cases
-   **Battery Die mid-recording**: `flutter_background_geolocation` persists state to disk native SQLite. On boot, app restores "Recording" state and resumes or finalizes.
-   **Server Rejection**: If server rejects an edit (e.g., "Locked Trail"), mobile marks entry as "Sync Error" in UI for user to resolve.

## 7. Map Generation Pipeline
1.  **Trigger**: User clicks "Publish" or "Generate Report".
2.  **Job**: `map_generation_queue`.
3.  **Worker**:
    -   Fetches Trail Geometry + POIs + Marking Symbols.
    -   Launches Headless Browser (Puppeteer).
    -   Loads a specialized "Printer Template" HTML page using MapLibre.
    -   Fits bounds to Trail.
    -   Wait for idle (tiles loaded).
    -   `page.screenshot()` -> PNG.
    -   `page.pdf()` -> PDF (with attached tabular data/legend).
    -   Saves to S3.
    -   Updates `MapArtifact` table.

## 8. Testing Strategy
-   **Unit**: Jest for NestJS services (Sync logic, Geometry util).
-   **E2E**: Supertest for API endpoints.
-   **Mobile Integration**: `flutter_test` + `integration_test` (simulating GPS stream).
-   **Field Checklist**:
    -   [ ] Airplane Mode -> Start Record -> Walk 1km -> Add Photo -> Stop.
    -   [ ] Kill App -> Relaunch -> Verify Track intact.
    -   [ ] Enable Data -> Verify Sync -> Check Web Admin.
