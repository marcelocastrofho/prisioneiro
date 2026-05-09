import { GameEngine } from '../src/services/game-engine.service';
import { Match } from '../src/models/match.model';

describe('GameEngine', () => {
  let gameEngine: GameEngine;

  beforeEach(() => {
    gameEngine = new GameEngine();
  });

  describe('calculateResult', () => {
    it('should return "both_win" when both players cooperate', () => {
      const result = gameEngine.calculateResult('cooperate', 'cooperate');
      expect(result).toBe('both_win');
    });

    it('should return "p1_win" when player 1 betrays and player 2 cooperates', () => {
      const result = gameEngine.calculateResult('betray', 'cooperate');
      expect(result).toBe('p1_win');
    });

    it('should return "p2_win" when player 1 cooperates and player 2 betrays', () => {
      const result = gameEngine.calculateResult('cooperate', 'betray');
      expect(result).toBe('p2_win');
    });

    it('should return "both_lose" when both players betray', () => {
      const result = gameEngine.calculateResult('betray', 'betray');
      expect(result).toBe('both_lose');
    });
  });

  describe('playMatch', () => {
    it('should create a match and return the match object', () => {
      const match = gameEngine.playMatch('match_id_1');
      expect(match).toBeInstanceOf(Match);
      expect(match.id).toBe('match_id_1');
      expect(match.status).toBe('ongoing');
    });
  });
});