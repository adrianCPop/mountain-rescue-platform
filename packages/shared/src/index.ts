export interface GeoPoint {
  lat: number;
  lon: number;
  alt?: number;
  timestamp: string; // ISO
}

export enum TrailStatus {
  DRAFT = 'draft',
  REVIEW = 'review',
  PUBLISHED = 'published',
}

export interface Trail {
  id: string; // UUID
  name: string;
  status: TrailStatus;
  points: GeoPoint[];
  // Simple GeoJSON representation for now
  geometry?: {
    type: 'LineString';
    coordinates: number[][];
  };
}

export interface SyncOperation {
  id: string;
  entity: 'trail' | 'poi';
  action: 'create' | 'update' | 'delete';
  payload: any;
  timestamp: string;
}
