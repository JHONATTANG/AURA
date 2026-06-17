import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';

/// Valida el JWT de acceso (MCD §5). Inyecta req.userId.
@Injectable()
export class JwtGuard implements CanActivate {
  constructor(private jwt: JwtService) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const req = ctx.switchToHttp().getRequest();
    const header: string = req.headers['authorization'] ?? '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!token) {
      throw new UnauthorizedException({ code: 'NO_TOKEN', message: 'No autenticado.' });
    }
    try {
      const payload = await this.jwt.verifyAsync(token, {
        secret: process.env.JWT_ACCESS_SECRET,
      });
      req.userId = payload.sub;
      return true;
    } catch {
      throw new UnauthorizedException({ code: 'BAD_TOKEN', message: 'Sesión expirada.' });
    }
  }
}
