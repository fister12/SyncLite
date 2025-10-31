import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { ApiProperty } from '@nestjs/swagger';
import { User } from '../../users/user.entity';

export enum NotificationType {
  VIDEO_UPDATE = 'video_update',
  TEST = 'test',
  SYSTEM = 'system',
}

@Entity('notifications')
export class Notification {
  @ApiProperty()
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @ApiProperty()
  @Column('uuid')
  userId!: string;

  @ApiProperty()
  @Column()
  title!: string;

  @ApiProperty()
  @Column('text')
  body!: string;

  @ApiProperty({ enum: NotificationType })
  @Column({
    type: 'varchar',
    default: NotificationType.SYSTEM,
  })
  type!: NotificationType;

  @ApiProperty()
  @Column('text', { nullable: true })
  metadata?: string;

  @ApiProperty()
  @Column({ default: false })
  isRead!: boolean;

  @ApiProperty()
  @Column({ default: false })
  isDeleted!: boolean;

  @ApiProperty()
  @Column({ default: false })
  sent!: boolean;

  @ApiProperty()
  @Column({ nullable: true })
  sentAt?: Date;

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

  // Removed NotificationJob relationship for now
}