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
import { Notification } from './notification.entity';

export enum JobStatus {
  PENDING = 'pending',
  PROCESSING = 'processing',
  COMPLETED = 'completed',
  FAILED = 'failed',
  DEAD_LETTER = 'dead_letter',
}

@Entity('notification_jobs')
export class NotificationJob {
  @ApiProperty()
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @ApiProperty()
  @Column('uuid')
  notificationId!: string;

  @ApiProperty({ enum: JobStatus })
  @Column({
    type: 'varchar',
    default: JobStatus.PENDING,
  })
  status!: JobStatus;

  @ApiProperty()
  @Column({ default: 0 })
  retries!: number;

  @ApiProperty()
  @Column({ default: 5 })
  maxRetries!: number;

  @ApiProperty()
  @Column('text', { nullable: true })
  lastError?: string;

  @ApiProperty()
  @Column({ nullable: true })
  processingAt?: Date;

  @ApiProperty()
  @Column({ nullable: true })
  completedAt?: Date;

  @ApiProperty()
  @Column({ nullable: true })
  failedAt?: Date;

  @ApiProperty()
  @CreateDateColumn()
  createdAt!: Date;

  @ApiProperty()
  @UpdateDateColumn()
  updatedAt!: Date;

  // Relations
  @ManyToOne(() => Notification, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'notificationId' })
  notification!: Notification;
}