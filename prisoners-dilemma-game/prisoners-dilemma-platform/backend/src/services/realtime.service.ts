import { Server } from 'socket.io';
import { MatchService } from '../services/matchmaking.service';
import { ParticipantService } from '../services/participant.service';

export class RealtimeService {
    private io: Server;
    private matchService: MatchService;
    private participantService: ParticipantService;

    constructor(server: any) {
        this.io = new Server(server);
        this.matchService = new MatchService();
        this.participantService = new ParticipantService();
        this.initializeSocketEvents();
    }

    private initializeSocketEvents() {
        this.io.on('connection', (socket) => {
            console.log('New client connected:', socket.id);

            socket.on('joinMatch', (matchCode: string) => {
                const participant = this.participantService.addParticipant(socket.id, matchCode);
                socket.join(matchCode);
                this.io.to(matchCode).emit('participantJoined', participant);
            });

            socket.on('submitMove', (data: { matchCode: string; move: string }) => {
                const result = this.matchService.processMove(data.matchCode, data.move);
                this.io.to(data.matchCode).emit('moveProcessed', result);
            });

            socket.on('disconnect', () => {
                console.log('Client disconnected:', socket.id);
                this.participantService.removeParticipant(socket.id);
            });
        });
    }
}