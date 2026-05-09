export type Move = 'cooperate' | 'betray';

export interface Match {
  id: string;
  code: string;
  players: string[];
  moves: Record<string, Move>;
  results?: Record<string, number>;
  createdAt: Date;
  updatedAt: Date;
}

export interface Participant {
  id: string;
  name: string;
  matchId: string;
  move?: Move;
}