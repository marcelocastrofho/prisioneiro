export interface Match {
  id: string;
  code: string;
  players: string[];
  moves: string[];
  status: 'waiting' | 'in_progress' | 'finished';
  createdAt: Date;
  updatedAt: Date;
}