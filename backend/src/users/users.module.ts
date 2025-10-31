import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from './user.entity';
import { FcmToken } from './entities/fcm-token.entity';

@Module({
  imports: [TypeOrmModule.forFeature([User, FcmToken])],
  providers: [],
  controllers: [],
  exports: [TypeOrmModule],
})
export class UsersModule {}