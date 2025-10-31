import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  JoinColumn,
  Index,
} from 'typeorm';
import { ApiProperty } from '@nestjs/swagger';
import { User } from '../../users/user.entity';
import { Video } from './video.entity';

@Entity('video_progress')
@Index(['userId', 'videoId'], { unique: true })
export class VideoProgress {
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
  @Column({ default: 0 })
  positionSeconds!: number;

  @ApiProperty()
  @Column({ type: 'decimal', precision: 5, scale: 2, default: 0 })
  completedPercent!: number;

  @ApiProperty()
  @Column({ default: false })
  isCompleted!: boolean;

  @ApiProperty()
  @Column({ default: false })
  synced!: boolean;

  @ApiProperty()
  @CreateDateColumn()
  createdAt!: Date;

  @ApiProperty()
  @UpdateDateColumn()
  updatedAt!: Date;

  // Relations
  @ManyToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'userId' })
  user!: User;

  @ManyToOne(() => Video, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'videoId' })
  video!: Video;
}