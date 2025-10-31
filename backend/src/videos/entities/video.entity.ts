import {
  Entity,
  PrimaryColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';
import { ApiProperty } from '@nestjs/swagger';

@Entity('videos')
export class Video {
  @ApiProperty()
  @PrimaryColumn()
  videoId!: string; // YouTube video ID

  @ApiProperty()
  @Column()
  title!: string;

  @ApiProperty()
  @Column('text')
  description!: string;

  @ApiProperty()
  @Column()
  thumbnailUrl!: string;

  @ApiProperty()
  @Column()
  channelId!: string;

  @ApiProperty()
  @Column()
  channelTitle!: string;

  @ApiProperty()
  @Column()
  publishedAt!: Date;

  @ApiProperty()
  @Column()
  durationSeconds!: number;

  @ApiProperty()
  @Column({ default: 0 })
  viewCount!: number;

  @ApiProperty()
  @Column({ default: 0 })
  likeCount!: number;

  @ApiProperty()
  @Column({ nullable: true })
  categoryId?: string;

  @ApiProperty()
  @Column('simple-array', { nullable: true })
  tags?: string[];

  @ApiProperty()
  @CreateDateColumn()
  createdAt!: Date;

  @ApiProperty()
  @UpdateDateColumn()
  updatedAt!: Date;

  // Simplified entity without complex relationships for SQLite compatibility
}