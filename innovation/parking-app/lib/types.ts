export interface RuleStatus {
  allowed: boolean;
  reason: string | null;
}

export interface Health {
  ok: boolean;
  pdb: string;
  user: string;
}

export interface ApiError {
  message: string;
}

export interface Lot {
  lotId: number;
  lotName: string;
  location: string;
  capacity: number;
  occupiedSpaces: number;
  freeSpaces: number;
}

export interface Attendant {
  attendantId: number;
  fullName: string;
}

export interface VehicleType {
  vehicleType: string;
  ratePerHour: number;
  freeMinutes: number;
  dailyCap: number;
}

export interface Reference {
  lots: Lot[];
  attendants: Attendant[];
  vehicleTypes: VehicleType[];
}

export interface EntryRequest {
  plate: string;
  vehicleType: string;
  lotId: number;
  attendantId?: number | null;
}

export interface EntryResponse {
  sessionId: string;
}

export interface ExitRequest {
  sessionId: number;
  method: string;
}

export interface ExitResponse {
  paymentId: string;
  fee: number;
}

export interface DashboardSummary {
  totalRevenue: number;
  activeVehicles: number;
  freeSpaces: number;
  capacity: number;
  openAlerts: number;
}

export interface DailyRevenue {
  day: string;
  revenue: number;
  payments: number;
}

export interface LotRevenue {
  lotId: number;
  lotName: string;
  capacity: number;
  occupiedSpaces: number;
  revenue: number;
}

export interface NewLotRequest {
  name: string;
  location: string;
  capacity: number;
}

export interface NewLotResponse {
  lotId: string;
}

export interface AlertRow {
  alertId: number;
  lotId: number | null;
  lotName: string | null;
  message: string;
  createdAt: string;
}

export interface AlertRunResponse {
  created: number;
}

export interface ActiveSession {
  sessionId: number;
  plate: string;
  vehicleType: string;
  lotId: number;
  lotName: string;
  entryTime: string;
  attendantName: string | null;
  quotedFee: number | null;
}

export interface SessionHistoryRow {
  sessionId: number;
  plate: string;
  vehicleType: string;
  lotName: string;
  entryTime: string;
  exitTime: string | null;
  fee: number | null;
  status: string;
}

export interface AuditRow {
  logId: number;
  tableName: string;
  operation: string;
  changedBy: string;
  changedAt: string;
  result: string;
  details: string | null;
}
