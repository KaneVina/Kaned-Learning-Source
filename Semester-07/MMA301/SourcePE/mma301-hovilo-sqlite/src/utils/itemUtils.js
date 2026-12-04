
import * as SQLite from 'expo-sqlite';
import { getDB, initDatabase } from './db';
let dbInitialized = false;
const ensureDbInitialized = async () => {
  if (!dbInitialized) {
    await initDatabase();
    dbInitialized = true;
  }
};

// ======= sưa hàm tạo id nếu cần =======
export const generateId = () => {
  return Date.now().toString();
};
// =======================================

// Get all items
export const getAllItems = async () => {
  await ensureDbInitialized();
  const db = getDB();

  try {
    const result = await db.getAllAsync('SELECT * FROM items ORDER BY created_at DESC');
    return result.map(item => ({
      ...item,
      // ====== sửa biến visited thành biến boolean yêu cầu của đề ======
      visited: item.visited === 1
      // =================================================================
    }));
  } catch (error) {
    console.error('Error getting items:', error);
    return [];
  }
};

// Add new item
export const addItem = async (itemData) => {
  await ensureDbInitialized();
  const db = getDB();

  try {
    const newItem = {
      // ========= sửa hàm tạo id nếu cần =======
      id: generateId(),
      // ====================================
      ...itemData,
      // ========= sửa biến visited ===========
      visited: false,
      // =====================================
      created_at: Date.now()
    };

    await db.runAsync(
      // ========== sửa query ===========
      'INSERT INTO items (id, name, location, type, rating, visited, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [

        newItem.id,
        newItem.name,
        newItem.location,
        newItem.type,
        newItem.rating,
        0,
        newItem.created_at
      ]
      // ====================================
    );

    return newItem;
  } catch (error) {
    console.error('Error adding item:', error);
    return null;
  }
};

// Update item
export const updateItem = async (id, updates) => {
  await ensureDbInitialized();
  const db = getDB();

  try {
    await db.runAsync(
      // ========= sửa query ===========
      'UPDATE items SET name=?, location=?, type=?, rating=?, visited=? WHERE id=?',
      [
        updates.name,
        updates.location,
        updates.type,
        updates.rating,
        updates.visited ? 1 : 0,
        id
      ]
      // ====================================
    );
    return true;
  } catch (error) {
    console.error('Error updating item:', error);
    return false;
  }
};

// Delete item
export const deleteItem = async (id) => {
  await ensureDbInitialized();
  const db = getDB();

  try {
    await db.runAsync('DELETE FROM items WHERE id=?', [id]);
    return true;
  } catch (error) {
    console.error('Error deleting item:', error);
    return false;
  }
};


// Không cần implement vì SQLite tự động persist
export const saveItems = async (items) => {
  return true;
};

// Validate item data
export const validateItem = (data) => {
  const errors = {};

  if (!data.name || data.name.trim().length === 0) {
    errors.name = 'Tên là bắt buộc';
  }

  if (!data.location || data.location.trim().length === 0) {
    errors.location = 'Địa điểm là bắt buộc';
  }

  if (!data.type || data.type.trim().length === 0) {
    errors.type = 'Loại là bắt buộc';
  }

  // ==========kiểm tra input dạng số======
  if (!data.rating) {
    errors.rating = 'Đánh giá là bắt buộc';
  } else if (typeof data.rating !== 'number') {
    errors.rating = 'Đánh giá phải là số';
  } else if (data.rating < 1 || data.rating > 5) {
    errors.rating = 'Đánh giá phải từ 1 đến 5';
  }
  // ===================================

  return {
    isValid: Object.keys(errors).length === 0,
    errors
  };
};

// ========== Hàm cần dùng ở tab số 2 ============
// Get done items
export const getDoneItems = async () => {
  await ensureDbInitialized();
  const db = getDB();

  try {
    const result = await db.getAllAsync('SELECT * FROM items WHERE visited=1 ORDER BY created_at DESC');
    return result.map(item => ({
      ...item,
      visited: true
    }));
  } catch (error) {
    console.error('Error getting visited items:', error);
    return [];
  }
};


// Get pending count
export const getPendingCount = async () => {
  await ensureDbInitialized();
  const db = getDB();

  try {
    const result = await db.getFirstAsync('SELECT COUNT(*) as count FROM items WHERE visited=0');
    return result.count;
  } catch (error) {
    console.error('Error getting unvisited count:', error);
    return 0;
  }
};
// ======================================================