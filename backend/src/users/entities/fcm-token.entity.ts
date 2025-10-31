import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { ApiProperty } from '@nestjs/swagger';
import { User } from '../user.entity';

export enum Platform {
  ANDROID = 'android',
  IOS = 'ios',
  WEB = 'web',
}

@Entity('fcm_tokens')
export class FcmToken {
  @ApiProperty()
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @ApiProperty()
  @Column('uuid')
  userId!: string;

  @ApiProperty()
  @Column()
  token!: string;

  @ApiProperty({ enum: Platform })
  @Column({
    type: 'enum',
    enum: Platform,
    default: Platform.ANDROID,
  })
  platform!: Platform;

  @ApiProperty()
  @Column({ default: true })
  isActive!: boolean;

  @ApiProperty()
  @CreateDateColumn()
  createdAt!: Date;

  // Relations
  @ManyToOne(() => User, {
    onDelete: 'CASCADE',
  })
  @JoinColumn({ name: 'userId' })
  user!: User;
}