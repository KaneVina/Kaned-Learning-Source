import React, { useState, useEffect } from "react";
import {
  View,
  Text,
  TextInput,
  TouchableOpacity,
  StyleSheet,
  Alert,
  Platform,
} from "react-native";
import DateTimePicker from "@react-native-community/datetimepicker";
import { getExpenses, updateExpense } from "../utils/storage";

const CATEGORIES = ["Food", "Entertainment", "Transport", "Other"];

function formatDate(date) {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, "0");
  const d = String(date.getDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

export default function ExpenseDetailScreen({ route, navigation }) {
  const { id } = route.params;
  const [expense, setExpense] = useState(null);
  const [editing, setEditing] = useState(false);

  const [expenseName, setExpenseName] = useState("");
  const [amount, setAmount] = useState("");
  const [date, setDate] = useState(new Date());
  const [showPicker, setShowPicker] = useState(false);
  const [category, setCategory] = useState(CATEGORIES[0]);

  useEffect(() => {
    (async () => {
      const list = await getExpenses();
      const found = list.find((e) => e.id === id);
      if (found) {
        setExpense(found);
        setExpenseName(found.expenseName);
        setAmount(String(found.amount));
        setDate(new Date(found.date));
        setCategory(found.category);
      }
    })();
  }, [id]);

  const handleSave = async () => {
    if (!expenseName.trim() || !amount.trim() || isNaN(Number(amount))) {
      Alert.alert("Sai dữ liệu", "Vui lòng kiểm tra lại tên và số tiền.");
      return;
    }
    await updateExpense(id, {
      expenseName: expenseName.trim(),
      amount: Number(amount),
      date: formatDate(date),
      category,
    });
    setEditing(false);
    navigation.navigate("Home");
  };

  if (!expense) {
    return (
      <View style={styles.container}>
        <Text>Đang tải...</Text>
      </View>
    );
  }

  if (!editing) {
    return (
      <View style={styles.container}>
        <Text style={styles.title}>Chi tiết khoản chi</Text>
        <Text style={styles.label}>Tên: {expense.expenseName}</Text>
        <Text style={styles.label}>Số tiền: {expense.amount.toLocaleString()} đ</Text>
        <Text style={styles.label}>Ngày: {expense.date}</Text>
        <Text style={styles.label}>Danh mục: {expense.category}</Text>
        <Text style={styles.label}>
          Yêu thích: {expense.isFavorite ? "Có" : "Không"}
        </Text>

        <TouchableOpacity
          style={styles.saveButton}
          onPress={() => setEditing(true)}
        >
          <Text style={styles.saveButtonText}>Edit</Text>
        </TouchableOpacity>
      </View>
    );
  }

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Chỉnh sửa khoản chi</Text>

      <Text style={styles.smallLabel}>Tên khoản chi</Text>
      <TextInput
        style={styles.input}
        value={expenseName}
        onChangeText={setExpenseName}
      />

      <Text style={styles.smallLabel}>Số tiền</Text>
      <TextInput
        style={styles.input}
        keyboardType="numeric"
        value={amount}
        onChangeText={setAmount}
      />

      <Text style={styles.smallLabel}>Ngày</Text>
      <TouchableOpacity style={styles.input} onPress={() => setShowPicker(true)}>
        <Text>{formatDate(date)}</Text>
      </TouchableOpacity>
      {showPicker && (
        <DateTimePicker
          value={date}
          mode="date"
          display={Platform.OS === "ios" ? "spinner" : "default"}
          onChange={(event, selectedDate) => {
            setShowPicker(false);
            if (selectedDate) setDate(selectedDate);
          }}
        />
      )}

      <Text style={styles.smallLabel}>Danh mục</Text>
      <View style={styles.categoryRow}>
        {CATEGORIES.map((cat) => (
          <TouchableOpacity
            key={cat}
            style={[
              styles.categoryChip,
              category === cat && styles.categoryChipActive,
            ]}
            onPress={() => setCategory(cat)}
          >
            <Text style={{ color: category === cat ? "#fff" : "#333" }}>
              {cat}
            </Text>
          </TouchableOpacity>
        ))}
      </View>

      <TouchableOpacity style={styles.saveButton} onPress={handleSave}>
        <Text style={styles.saveButtonText}>Save changes</Text>
      </TouchableOpacity>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16, backgroundColor: "#fff" },
  title: { fontSize: 20, fontWeight: "bold", marginBottom: 16 },
  label: { fontSize: 16, marginBottom: 8 },
  smallLabel: { fontSize: 14, color: "#555", marginTop: 10, marginBottom: 4 },
  input: {
    borderWidth: 1,
    borderColor: "#ddd",
    borderRadius: 8,
    padding: 10,
    justifyContent: "center",
  },
  categoryRow: { flexDirection: "row", flexWrap: "wrap", marginTop: 4 },
  categoryChip: {
    borderWidth: 1,
    borderColor: "#ccc",
    borderRadius: 20,
    paddingVertical: 6,
    paddingHorizontal: 14,
    marginRight: 8,
    marginBottom: 8,
  },
  categoryChipActive: { backgroundColor: "tomato", borderColor: "tomato" },
  saveButton: {
    backgroundColor: "tomato",
    padding: 14,
    borderRadius: 10,
    alignItems: "center",
    marginTop: 20,
  },
  saveButtonText: { color: "#fff", fontWeight: "bold", fontSize: 16 },
});
