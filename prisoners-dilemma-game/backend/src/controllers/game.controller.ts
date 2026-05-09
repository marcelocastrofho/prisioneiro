import { Request, Response } from 'express';

interface PlayerMove {
    player1: string;
    player2: string;
}

interface Payoff {
    player1: number;
    player2: number;
}

const payoffMatrix: Record<string, Record<string, Payoff>> = {
    'Cooperate': {
        'Cooperate': { player1: 3, player2: 3 },
        'Betray': { player1: 0, player2: 5 },
    },
    'Betray': {
        'Cooperate': { player1: 5, player2: 0 },
        'Betray': { player1: 1, player2: 1 },
    },
};

export const playGame = (req: Request, res: Response) => {
    const { player1, player2 }: PlayerMove = req.body;

    if (!payoffMatrix[player1] || !payoffMatrix[player1][player2]) {
        return res.status(400).json({ error: 'Invalid moves' });
    }

    const result = payoffMatrix[player1][player2];
    return res.json(result);
};