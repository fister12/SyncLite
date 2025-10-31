import { ConfigService } from '@nestjs/config';
import { TypeOrmModuleOptions } from '@nestjs/typeorm';
import { DataSource, DataSourceOptions } from 'typeorm';
import { User } from '../users/user.entity';
import { Video } from '../videos/entities/video.entity';
import { Notification } from '../notifications/entities/notification.entity';

export const databaseConfig = (
  configService: ConfigService,
): TypeOrmModuleOptions => {
  const nodeEnv = configService.get<string>('NODE_ENV', 'development');
  const dbType = configService.get<string>('DB_TYPE', 'sqlite');

  console.log('Database config:', { nodeEnv, dbType });

  if (dbType === 'sqlite') {
    const config = {
      type: 'sqlite' as const,
      database: configService.get<string>('DB_NAME', 'streamsync.sqlite'),
      entities: [User, Video, Notification],
      synchronize: nodeEnv === 'development',
      logging: nodeEnv === 'development',
    };
    console.log('SQLite config:', config);
    return config;
  }

  return {
    type: 'postgres',
    host: configService.get<string>('DB_HOST', 'localhost'),
    port: configService.get<number>('DB_PORT', 5432),
    username: configService.get<string>('DB_USERNAME', 'postgres'),
    password: configService.get<string>('DB_PASSWORD', 'password'),
    database: configService.get<string>('DB_NAME', 'streamsync'),
    entities: [User, Video, Notification],
    migrations: [__dirname + '/../migrations/*{.ts,.js}'],
    synchronize: nodeEnv === 'development',
    logging: nodeEnv === 'development',
    ssl: nodeEnv === 'production' 
      ? { rejectUnauthorized: false } 
      : false,
  };
};

// For TypeORM CLI
const config = new ConfigService();
const dbType = config.get<string>('DB_TYPE', 'sqlite');

export const dataSourceOptions: DataSourceOptions = dbType === 'sqlite' 
  ? {
      type: 'sqlite',
      database: config.get<string>('DB_NAME', 'streamsync.sqlite'),
      entities: [User, Video, Notification],
      migrations: [__dirname + '/../migrations/*{.ts,.js}'],
      synchronize: false,
      logging: config.get<string>('NODE_ENV') === 'development',
    }
  : {
      type: 'postgres',
      host: config.get<string>('DB_HOST', 'localhost'),
      port: config.get<number>('DB_PORT', 5432),
      username: config.get<string>('DB_USERNAME', 'postgres'),
      password: config.get<string>('DB_PASSWORD', 'password'),
      database: config.get<string>('DB_NAME', 'streamsync'),
      entities: [User, Video, Notification],
      migrations: [__dirname + '/../migrations/*{.ts,.js}'],
      synchronize: false,
      logging: config.get<string>('NODE_ENV') === 'development',
    };

export default new DataSource(dataSourceOptions);