import { Request, Response } from 'express';
import { MatchRepository } from '../repositories/match.repository';
import { ParticipantRepository } from '../repositories/participant.repository';

export class MonitoringController {
    private matchRepository: MatchRepository;
    private participantRepository: ParticipantRepository;

    constructor() {
        this.matchRepository = new MatchRepository();
        this.participantRepository = new ParticipantRepository();
    }

    public async getActiveMatches(req: Request, res: Response): Promise<void> {
        try {
            const matches = await this.matchRepository.findActiveMatches();
            res.status(200).json(matches);
        } catch (error) {
            res.status(500).json({ message: 'Error retrieving active matches', error });
        }
    }

    public async getMatchDetails(req: Request, res: Response): Promise<void> {
        const matchId = req.params.id;
        try {
            const matchDetails = await this.matchRepository.findMatchById(matchId);
            if (!matchDetails) {
                res.status(404).json({ message: 'Match not found' });
                return;
            }
            res.status(200).json(matchDetails);
        } catch (error) {
            res.status(500).json({ message: 'Error retrieving match details', error });
        }
    }

    public async getParticipantsInMatch(req: Request, res: Response): Promise<void> {
        const matchId = req.params.id;
        try {
            const participants = await this.participantRepository.findParticipantsByMatchId(matchId);
            res.status(200).json(participants);
        } catch (error) {
            res.status(500).json({ message: 'Error retrieving participants', error });
        }
    }
}