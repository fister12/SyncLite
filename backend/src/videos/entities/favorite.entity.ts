import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
  Index,
} from 'typeorm';
import { ApiProperty } from '@nestjs/swagger';
import { User } from '../../users/user.entity';
import { Video } from './video.entity';

@Entity('favorites')
@Index(['userId', 'videoId'], { unique: true })
export class Favorite {
  @ApiProperty()
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @ApiProperty()
  @Column('uuid')
  userId!: string;

  @ApiProperty()
  @Column()
  videoId!: string;

  @ApiProperty()
  @Column({ default: false })
  synced!: boolean;

  @ApiProperty()
  @CreateDateColumn()
  createdAt!: Date;

  // Relations
  @ManyToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'userId' })
  user!: User;

  @ManyToOne(() => Video, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'videoId' })
  video!: Video;
}