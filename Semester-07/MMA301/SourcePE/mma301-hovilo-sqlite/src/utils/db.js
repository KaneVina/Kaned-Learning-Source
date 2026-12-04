import * as SQLite from 'expo-sqlite';

const DB_NAME = 'mma.db';
const TABLE_NAME = 'items';

let db = null;

export const getDB = () => {
  if (!db) {
    db = SQLite.openDatabaseSync(DB_NAME);
  }
  return db;
};

// Khởi tạo bảng
export const initDatabase = async () => {
  const db = getDB();
  return await db.execAsync(
    `CREATE TABLE IF NOT EXISTS ${TABLE_NAME} (
           id TEXT PRIMARY KEY NOT NULL,
           name TEXT NOT NULL,
           location TEXT NOT NULL,
           type TEXT NOT NULL,
           rating REAL NOT NULL,
           visited INTEGER DEFAULT 0,
           created_at INTEGER NOT NULL
      );`)
};