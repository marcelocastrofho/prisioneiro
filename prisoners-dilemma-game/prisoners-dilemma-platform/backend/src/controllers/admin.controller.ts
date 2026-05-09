import { Request, Response } from 'express';
import { MatchService } from '../services/matchmaking.service';
import { CodeGeneratorService } from '../services/code-generator.service';

export class AdminController {
    private matchService: MatchService;
    private codeGeneratorService: CodeGeneratorService;

    constructor() {
        this.matchService = new MatchService();
        this.codeGeneratorService = new CodeGeneratorService();
    }

    public async createMatch(req: Request, res: Response): Promise<void> {
        try {
            const matchData = req.body;
            const match = await this.matchService.createMatch(matchData);
            res.status(201).json(match);
        } catch (error) {
            res.status(500).json({ message: error.message });
        }
    }

    public async generateMatchCode(req: Request, res: Response): Promise<void> {
        try {
            const matchId = req.params.id;
            const code = await this.codeGeneratorService.generateCode(matchId);
            res.status(200).json({ code });
        } catch (error) {
            res.status(500).json({ message: error.message });
        }
    }

    public async getAllMatches(req: Request, res: Response): Promise<void> {
        try {
            const matches = await this.matchService.getAllMatches();
            res.status(200).json(matches);
        } catch (error) {
            res.status(500).json({ message: error.message });
        }
    }
}