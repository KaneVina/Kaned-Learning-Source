import AsyncStorage from "@react-native-async-storage/async-storage";

const STORAGE_KEY = "EXPENSES_LIST";

export const getExpenses = async () => {
  try {
    const raw = await AsyncStorage.getItem(STORAGE_KEY);
    return raw ? JSON.parse(raw) : [];
  } catch (e) {
    console.log("getExpenses error:", e);
    return [];
  }
};

export const saveExpenses = async (list) => {
  try {
    await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(list));
  } catch (e) {
    console.log("saveExpenses error:", e);
  }
};

export const addExpense = async (expense) => {
  const list = await getExpenses();
  const newExpense = { ...expense, id: Date.now().toString(), isFavorite: false };
  const newList = [...list, newExpense];
  await saveExpenses(newList);
  return newList;
};

export const deleteExpense = async (id) => {
  const list = await getExpenses();
  const newList = list.filter((item) => item.id !== id);
  await saveExpenses(newList);
  return newList;
};

export const updateExpense = async (id, updatedFields) => {
  const list = await getExpenses();
  const newList = list.map((item) =>
    item.id === id ? { ...item, ...updatedFields } : item
  );
  await saveExpenses(newList);
  return newList;
};

export const toggleFavorite = async (id) => {
  const list = await getExpenses();
  const newList = list.map((item) =>
    item.id === id ? { ...item, isFavorite: !item.isFavorite } : item
  );
  await saveExpenses(newList);
  return newList;
};
