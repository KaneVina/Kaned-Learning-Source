import React, { useState } from "react";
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
import { addExpense } from "../utils/storage";

const CATEGORIES = ["Food", "Entertainment", "Transport", "Other"];

function formatDate(date) {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, "0");
  const d = String(date.getDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

export default function AddExpenseScreen({ navigation }) {
  const [expenseName, setExpenseName] = useState("");
  const [amount, setAmount] = useState("");
  const [date, setDate] = useState(new Date());
  const [showPicker, setShowPicker] = useState(false);
  const [category, setCategory] = useState(CATEGORIES[0]);

  const resetForm = () => {
    setExpenseName("");
    setAmount("");
    setDate(new Date());
    setCategory(CATEGORIES[0]);
  };

  const handleSave = () => {
    if (!expenseName.trim() || !amount.trim()) {
      Alert.alert("Thiếu thông tin", "Vui lòng nhập đầy đủ tên và số tiền.");
      return;
    }
    if (isNaN(Number(amount))) {
      Alert.alert("Sai định dạng", "Số tiền phải là một con số.");
      return;
    }

    Alert.alert("Xác nhận", "Bạn có muốn lưu khoản chi tiêu này không?", [
      { text: "Huỷ", style: "cancel" },
      {
        text: "Lưu",
        onPress: async () => {
          await addExpense({
            expenseName: expenseName.trim(),
            amount: Number(amount),
            date: formatDate(date),
            category,
          });
          resetForm();
          navigation.navigate("Home");
        },
      },
    ]);
  };

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Thêm khoản chi tiêu</Text>

      <Text style={styles.label}>Tên khoản chi</Text>
      <TextInput
        style={styles.input}
        placeholder="VD: Groceries"
        value={expenseName}
        onChangeText={setExpenseName}
      />

      <Text style={styles.label}>Số tiền</Text>
      <TextInput
        style={styles.input}
        placeholder="VD: 20.0"
        keyboardType="numeric"
        value={amount}
        onChangeText={setAmount}
      />

      <Text style={styles.label}>Ngày</Text>
      <TouchableOpacity
        style={styles.input}
        onPress={() => setShowPicker(true)}
      >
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

      <Text style={styles.label}>Danh mục</Text>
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
            <Text
              style={{ color: category === cat ? "#fff" : "#333" }}
            >
              {cat}
            </Text>
          </TouchableOpacity>
        ))}
      </View>

      <TouchableOpacity style={styles.saveButton} onPress={handleSave}>
        <Text style={styles.saveButtonText}>Save</Text>
      </TouchableOpacity>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16, backgroundColor: "#fff" },
  title: { fontSize: 20, fontWeight: "bold", marginBottom: 16 },
  label: { fontSize: 14, color: "#555", marginTop: 10, marginBottom: 4 },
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
