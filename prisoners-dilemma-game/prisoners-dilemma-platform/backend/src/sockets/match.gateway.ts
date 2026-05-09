import { WebSocketGateway, WebSocketServer, SubscribeMessage, WebSocket } from '@nestjs/websockets';
import { Server } from 'socket.io';
import { MatchService } from '../services/matchmaking.service';
import { Match } from '../models/match.model';

@WebSocketGateway({ cors: true })
export class MatchGateway {
  @WebSocketServer()
  server: Server;

  constructor(private readonly matchService: MatchService) {}

  @SubscribeMessage('joinMatch')
  handleJoinMatch(client: WebSocket, matchCode: string): void {
    const match: Match = this.matchService.getMatchByCode(matchCode);
    if (match) {
      client.join(matchCode);
      this.server.to(matchCode).emit('playerJoined', { playerId: client.id, matchCode });
    } else {
      client.emit('error', 'Match not found');
    }
  }

  @SubscribeMessage('submitMove')
  handleSubmitMove(client: WebSocket, { matchCode, move }): void {
    const match: Match = this.matchService.getMatchByCode(matchCode);
    if (match) {
      const result = this.matchService.processMove(match, client.id, move);
      this.server.to(matchCode).emit('moveProcessed', result);
    } else {
      client.emit('error', 'Match not found');
    }
  }

  @SubscribeMessage('disconnect')
  handleDisconnect(client: WebSocket): void {
    // Handle player disconnection logic if necessary
  }
}