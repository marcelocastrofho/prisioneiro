import { Injectable } from '@nestjs/common';
import { MatchRepository } from '../repositories/match.repository';
import { ParticipantRepository } from '../repositories/participant.repository';
import { Match } from '../models/match.model';
import { Participant } from '../models/participant.model';

@Injectable()
export class MatchmakingService {
  constructor(
    private readonly matchRepository: MatchRepository,
    private readonly participantRepository: ParticipantRepository,
  ) {}

  async createMatch(): Promise<Match> {
    const match = await this.matchRepository.create();
    return match;
  }

  async joinMatch(matchCode: string, participantName: string): Promise<Participant> {
    const match = await this.matchRepository.findByCode(matchCode);
    if (!match) {
      throw new Error('Match not found');
    }

    const participant = await this.participantRepository.create(participantName, match.id);
    return participant;
  }

  async getMatchStatus(matchCode: string): Promise<Match> {
    const match = await this.matchRepository.findByCode(matchCode);
    if (!match) {
      throw new Error('Match not found');
    }

    return match;
  }
}