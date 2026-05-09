import { Participant } from '../models/participant.model';

class ParticipantRepository {
    private participants: Participant[] = [];

    addParticipant(participant: Participant): void {
        this.participants.push(participant);
    }

    getParticipantsByMatchId(matchId: string): Participant[] {
        return this.participants.filter(participant => participant.matchId === matchId);
    }

    removeParticipant(participantId: string): void {
        this.participants = this.participants.filter(participant => participant.id !== participantId);
    }

    clearParticipantsByMatchId(matchId: string): void {
        this.participants = this.participants.filter(participant => participant.matchId !== matchId);
    }
}

export default new ParticipantRepository();