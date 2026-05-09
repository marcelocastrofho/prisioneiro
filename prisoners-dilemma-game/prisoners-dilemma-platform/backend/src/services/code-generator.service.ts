import { v4 as uuidv4 } from 'uuid';

class CodeGeneratorService {
    generateMatchCode(): string {
        return uuidv4();
    }

    generateMultipleCodes(count: number): string[] {
        const codes: string[] = [];
        for (let i = 0; i < count; i++) {
            codes.push(this.generateMatchCode());
        }
        return codes;
    }
}

export default new CodeGeneratorService();