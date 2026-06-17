import {
  ConflictException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as argon2 from 'argon2';
import { PrismaService } from '../common/prisma.service';
import { LoginDto, RegisterDto } from './dto';

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwt: JwtService,
  ) {}

  private async issueTokens(userId: string) {
    const accessToken = await this.jwt.signAsync(
      { sub: userId },
      {
        secret: process.env.JWT_ACCESS_SECRET,
        expiresIn: process.env.JWT_ACCESS_TTL ?? '24h',
      },
    );
    const refreshToken = await this.jwt.signAsync(
      { sub: userId, t: 'refresh' },
      {
        secret: process.env.JWT_REFRESH_SECRET,
        expiresIn: process.env.JWT_REFRESH_TTL ?? '30d',
      },
    );
    return { accessToken, refreshToken };
  }

  async register(dto: RegisterDto) {
    const exists = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });
    if (exists) {
      throw new ConflictException({
        code: 'EMAIL_TAKEN',
        message: 'Este correo ya está registrado. ¿Olvidaste tu contraseña?',
      });
    }
    const user = await this.prisma.user.create({
      data: {
        email: dto.email,
        fullName: dto.fullName,
        passwordHash: await argon2.hash(dto.password),
      },
    });
    return { user: this.publicUser(user) };
  }

  async login(dto: LoginDto) {
    const user = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });
    if (!user || !(await argon2.verify(user.passwordHash, dto.password))) {
      throw new UnauthorizedException({
        code: 'BAD_CREDENTIALS',
        message: 'Credenciales incorrectas.',
      });
    }
    const tokens = await this.issueTokens(user.id);
    return { ...tokens, user: this.publicUser(user) };
  }

  private publicUser(u: any) {
    return {
      id: u.id,
      email: u.email,
      full_name: u.fullName,
      role: u.role,
      email_verified: u.emailVerified,
    };
  }
}
