export type PlayerAction = 'Cooperate' | 'Betray';

export interface RoundResult {
    player1Action: PlayerAction;
    player2Action: PlayerAction;
    outcome: string;
}

export interface GameRequest {
    player1Action: PlayerAction;
    player2Action: PlayerAction;
}

export interface GameResponse {
    result: RoundResult;
}