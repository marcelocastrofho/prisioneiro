import { Match } from '../models/match.model';

export class MatchRepository {
    private matches: Match[] = [];

    createMatch(match: Match): Match {
        this.matches.push(match);
        return match;
    }

    getMatchById(matchId: string): Match | undefined {
        return this.matches.find(match => match.id === matchId);
    }

    getAllMatches(): Match[] {
        return this.matches;
    }

    updateMatch(matchId: string, updatedMatch: Partial<Match>): Match | undefined {
        const matchIndex = this.matches.findIndex(match => match.id === matchId);
        if (matchIndex !== -1) {
            this.matches[matchIndex] = { ...this.matches[matchIndex], ...updatedMatch };
            return this.matches[matchIndex];
        }
        return undefined;
    }

    deleteMatch(matchId: string): boolean {
        const matchIndex = this.matches.findIndex(match => match.id === matchId);
        if (matchIndex !== -1) {
            this.matches.splice(matchIndex, 1);
            return true;
        }
        return false;
    }
}