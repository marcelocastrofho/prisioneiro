export interface Participant {
  id: string;
  name: string;
  matchCode: string;
  move: 'cooperate' | 'betray' | null;
  score: number;
}