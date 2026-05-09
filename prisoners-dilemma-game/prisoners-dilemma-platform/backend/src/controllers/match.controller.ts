import { Request, Response } from 'express';
import { MatchService } from '../services/matchmaking.service';
import { Match } from '../models/match.model';

export class MatchController {
    private matchService: MatchService;

    constructor() {
        this.matchService = new MatchService();
    }

    public async createMatch(req: Request, res: Response): Promise<void> {
        try {
            const match: Match = await this.matchService.createMatch(req.body);
            res.status(201).json(match);
        } catch (error) {
            res.status(500).json({ message: error.message });
        }
    }

    public async generateMatchCode(req: Request, res: Response): Promise<void> {
        try {
            const code = await this.matchService.generateMatchCode(req.params.matchId);
            res.status(200).json({ code });
        } catch (error) {
            res.status(500).json({ message: error.message });
        }
    }

    public async joinMatch(req: Request, res: Response): Promise<void> {
        try {
            const result = await this.matchService.joinMatch(req.params.code, req.body.participant);
            res.status(200).json(result);
        } catch (error) {
            res.status(500).json({ message: error.message });
        }
    }

    public async getMatchStatus(req: Request, res: Response): Promise<void> {
        try {
            const status = await this.matchService.getMatchStatus(req.params.matchId);
            res.status(200).json(status);
        } catch (error) {
            res.status(500).json({ message: error.message });
        }
    }
}