import { Injectable } from '@nestjs/common';
import { Match } from '../models/match.model';
import { Participant } from '../models/participant.model';
import { MatchRepository } from '../repositories/match.repository';
import { ParticipantRepository } from '../repositories/participant.repository';

@Injectable()
export class GameEngineService {
  constructor(
    private readonly matchRepository: MatchRepository,
    private readonly participantRepository: ParticipantRepository,
  ) {}

  async createMatch(): Promise<Match> {
    const match = new Match();
    match.status = 'waiting';
    return await this.matchRepository.save(match);
  }

  async joinMatch(matchId: string, participantId: string): Promise<Match> {
    const match = await this.matchRepository.findById(matchId);
    const participant = await this.participantRepository.findById(participantId);

    if (!match || !participant) {
      throw new Error('Match or participant not found');
    }

    match.participants.push(participant);
    return await this.matchRepository.update(match);
  }

  async submitMove(matchId: string, participantId: string, move: string): Promise<Match> {
    const match = await this.matchRepository.findById(matchId);

    if (!match) {
      throw new Error('Match not found');
    }

    const participant = match.participants.find(p => p.id === participantId);
    if (!participant) {
      throw new Error('Participant not found in this match');
    }

    participant.move = move;
    return await this.matchRepository.update(match);
  }

  async calculateResults(matchId: string): Promise<any> {
    const match = await this.matchRepository.findById(matchId);

    if (!match) {
      throw new Error('Match not found');
    }

    const results = this.evaluateMoves(match.participants);
    match.status = 'finished';
    match.results = results;

    return await this.matchRepository.update(match);
  }

  private evaluateMoves(participants: Participant[]): any {
    const moves = participants.map(p => p.move);
    // Implement the logic to evaluate the moves based on the Prisoner's Dilemma rules
    // Return the results based on the moves
  }
}