import { Injectable, Logger, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ConfigService } from '@nestjs/config';
import { Notification } from './entities/notification.entity';
import { NotificationJob } from './entities/notification-job.entity';
import { FcmToken, Platform } from '../users/entities/fcm-token.entity';
import { User } from '../users/user.entity';
import { CreateNotificationDto } from './dto/create-notification.dto';
import { NotificationType } from './entities/notification.entity';
import { JobStatus } from './entities/notification-job.entity';

interface FirebaseMessage {
  token: string;
  notification: {
    title: string;
    body: string;
  };
  data?: Record<string, string>;
  android?: {
    priority: 'high' | 'normal';
  };
  apns?: {
    payload: {
      aps: {
        alert: {
          title: string;
          body: string;
        };
        sound: string;
      };
    };
  };
}

@Injectable()
export class NotificationService {
  private readonly logger = new Logger(NotificationService.name);
  private firebaseAdmin: any = null;

  constructor(
    @InjectRepository(Notification)
    private notificationRepository: Repository<Notification>,
    @InjectRepository(NotificationJob)
    private notificationJobRepository: Repository<NotificationJob>,
    @InjectRepository(FcmToken)
    private fcmTokenRepository: Repository<FcmToken>,
    @InjectRepository(User)
    private userRepository: Repository<User>,
    private configService: ConfigService,
  ) {
    this.initializeFirebase();
  }

  private async initializeFirebase() {
    try {
      // For now, we'll skip Firebase initialization as it requires service account keys
      // In a real application, you would:
      // 1. Install firebase-admin: npm install firebase-admin
      // 2. Set up service account credentials
      // 3. Initialize Firebase Admin SDK
      
      const firebaseConfig = this.configService.get<string>('FIREBASE_SERVICE_ACCOUNT_KEY');
      if (firebaseConfig) {
        this.logger.log('Firebase Admin SDK would be initialized here');
        // const admin = require('firebase-admin');
        // const serviceAccount = JSON.parse(firebaseConfig);
        // this.firebaseAdmin = admin.initializeApp({
        //   credential: admin.credential.cert(serviceAccount),
        // });
      } else {
        this.logger.warn('Firebase configuration not found. Push notifications will be logged only.');
      }
    } catch (error) {
      this.logger.error('Failed to initialize Firebase:', error);
    }
  }

  async createNotification(createNotificationDto: CreateNotificationDto): Promise<Notification> {
    const notification = this.notificationRepository.create(createNotificationDto);
    return await this.notificationRepository.save(notification);
  }

  async getNotificationsForUser(userId: string, limit: number = 20, offset: number = 0): Promise<{ notifications: Notification[]; total: number }> {
    const [notifications, total] = await this.notificationRepository.findAndCount({
      where: { userId },
      order: { createdAt: 'DESC' },
      take: limit,
      skip: offset,
    });

    return { notifications, total };
  }

  async markAsRead(notificationId: string, userId: string): Promise<Notification> {
    const notification = await this.notificationRepository.findOne({
      where: { id: notificationId, userId },
    });

    if (!notification) {
      throw new BadRequestException('Notification not found');
    }

    notification.isRead = true;
    notification.updatedAt = new Date();

    return await this.notificationRepository.save(notification);
  }

  async markAllAsRead(userId: string): Promise<void> {
    await this.notificationRepository.update(
      { userId, isRead: false },
      { isRead: true, updatedAt: new Date() }
    );
  }

  async getUnreadCount(userId: string): Promise<number> {
    return await this.notificationRepository.count({
      where: { userId, isRead: false },
    });
  }

  async registerFcmToken(userId: string, token: string, platform: string): Promise<FcmToken> {
    // Check if token already exists
    const existingToken = await this.fcmTokenRepository.findOne({
      where: { token },
    });

    if (existingToken) {
      // Update existing token
      existingToken.userId = userId;
      existingToken.platform = platform as Platform;
      existingToken.isActive = true;
      return await this.fcmTokenRepository.save(existingToken);
    }

    // Create new token
    const fcmToken = this.fcmTokenRepository.create({
      userId,
      token,
      platform: platform as Platform,
      isActive: true,
    });

    return await this.fcmTokenRepository.save(fcmToken);
  }

  async unregisterFcmToken(token: string): Promise<void> {
    await this.fcmTokenRepository.update(
      { token },
      { isActive: false }
    );
  }

  async sendNotificationToUser(userId: string, title: string, message: string, type: NotificationType = NotificationType.SYSTEM, data?: Record<string, any>): Promise<void> {
    // Create notification record
    const notification = await this.createNotification({
      userId,
      title,
      message,
      type,
      data,
    });

    // Get user's active FCM tokens
    const fcmTokens = await this.fcmTokenRepository.find({
      where: { userId, isActive: true },
    });

    if (fcmTokens.length === 0) {
      this.logger.log(`No active FCM tokens for user ${userId}`);
      return;
    }

    // Send push notification to all user's devices
    for (const fcmToken of fcmTokens) {
      try {
        await this.sendPushNotification(fcmToken.token, title, message, data);
      } catch (error) {
        this.logger.error(`Failed to send push notification to token ${fcmToken.token}:`, error);
        // Optionally deactivate invalid tokens
        if (error instanceof Error && 'code' in error && error.code === 'messaging/registration-token-not-registered') {
          await this.unregisterFcmToken(fcmToken.token);
        }
      }
    }
  }

  async sendTestNotification(userId: string): Promise<{ success: boolean; message: string }> {
    const user = await this.userRepository.findOne({ where: { id: userId } });
    if (!user) {
      throw new BadRequestException('User not found');
    }

    const title = '🧪 Test Notification';
    const message = `Hello ${user.name}! This is a test notification sent at ${new Date().toLocaleString()}.`;

    try {
      await this.sendNotificationToUser(
        userId,
        title,
        message,
        NotificationType.TEST,
        {
          testId: Date.now().toString(),
          timestamp: new Date().toISOString(),
        }
      );

      return {
        success: true,
        message: 'Test notification sent successfully!',
      };
    } catch (error) {
      this.logger.error('Failed to send test notification:', error);
      return {
        success: false,
        message: 'Failed to send test notification',
      };
    }
  }

  private async sendPushNotification(token: string, title: string, body: string, data?: Record<string, any>): Promise<void> {
    if (!this.firebaseAdmin) {
      this.logger.log(`[MOCK PUSH] Token: ${token.substring(0, 20)}...`);
      this.logger.log(`[MOCK PUSH] Title: ${title}`);
      this.logger.log(`[MOCK PUSH] Body: ${body}`);
      if (data) {
        this.logger.log(`[MOCK PUSH] Data:`, data);
      }
      return;
    }

    const message: FirebaseMessage = {
      token,
      notification: {
        title,
        body,
      },
      android: {
        priority: 'high',
      },
      apns: {
        payload: {
          aps: {
            alert: {
              title,
              body,
            },
            sound: 'default',
          },
        },
      },
    };

    if (data) {
      // Convert all data values to strings as required by FCM
      message.data = Object.entries(data).reduce((acc, [key, value]) => {
        acc[key] = String(value);
        return acc;
      }, {} as Record<string, string>);
    }

    // This would be the actual Firebase call:
    // await this.firebaseAdmin.messaging().send(message);
  }

  // Simplified job management - for future implementation
  async createNotificationJob(notificationId: string): Promise<NotificationJob> {
    const job = this.notificationJobRepository.create({
      notificationId,
      status: JobStatus.PENDING,
    });

    return await this.notificationJobRepository.save(job);
  }
}