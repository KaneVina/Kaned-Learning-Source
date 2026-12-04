import AsyncStorage from '@react-native-async-storage/async-storage'

const ITEMS_KEY = 'items'

// Generate unique ID
export const generateId = () => {
  return Date.now().toString()
}

// Get all items
export const getAllItems = async () => {
  try {
    const data = await AsyncStorage.getItem(ITEMS_KEY)
    return data ? JSON.parse(data) : []
  } catch (error) {
    console.error('Error getting items:', error)
    return []
  }
}

// Save items
export const saveItems = async (items) => {
  try {
    await AsyncStorage.setItem(ITEMS_KEY, JSON.stringify(items))
    return true
  } catch (error) {
    console.error('Error saving items:', error)
    return false
  }
}

// ============= sửa hàm addItem ==========
export const addItem = async (itemData) => {
  try {
    const items = await getAllItems()
    const newItem = {
      id: generateId(),
      ...itemData,
      // ===== sửa tên biến mặc định =======
      visited: false // Default to false
      //====================================
    }
    items.push(newItem)
    await saveItems(items)
    return newItem
  } catch (error) {
    console.error('Error adding item:', error)
    return null
  }
}

// Update item
export const updateItem = async (id, updates) => {
  try {
    const items = await getAllItems()
    const updatedItems = items.map(item =>
      item.id === id ? { ...item, ...updates } : item
    )
    await saveItems(updatedItems)
    return true
  } catch (error) {
    console.error('Error updating item:', error)
    return false
  }
}

// Delete item
export const deleteItem = async (id) => {
  try {
    const items = await getAllItems()
    const filteredItems = items.filter(item => item.id !== id)
    await saveItems(filteredItems)
    return true
  } catch (error) {
    console.error('Error deleting item:', error)
    return false
  }
}



// Validate item data
export const validateItem = (data) => {
  const errors = {}

  if (!data.name || data.name.trim().length === 0) {
    errors.name = 'Name is required'
  }

  if (!data.location || data.location.trim().length === 0) {
    errors.location = 'Location is required'
  }

  if (!data.type || data.type.trim().length === 0) {
    errors.type = 'Type is required'
  }

  // ==========kiểm tra input dạng số======
  if (!data.rating) {
    errors.rating = 'Rating is required'
  }
  if (typeof data.rating !== 'number') {
    errors.rating = 'Rating must be a number'
  }
  if (data.rating < 1 || data.rating > 5) {
    errors.rating = 'Rating must be between 1 and 5'
  }
  // ===================================
  return {
    isValid: Object.keys(errors).length === 0,
    errors
  }
}



// ========== Hàm cần dùng ở tab số 2 ============
// Lấy tất cả những item đã visited
export const getDoneItems = async () => {
  try {
    const items = await getAllItems()
    return items.filter(item => item.visited)
  } catch (error) {
    console.error('Error getting done items:', error)
    return []
  }
}

//Đếm số những item đã visited
export const getPendingCount = async () => {
  try {
    const items = await getAllItems()
    return items.filter(item => !item.visited).length
  } catch (error) {
    console.error('Error getting pending count:', error)
    return 0
  }
}
// ==========================================