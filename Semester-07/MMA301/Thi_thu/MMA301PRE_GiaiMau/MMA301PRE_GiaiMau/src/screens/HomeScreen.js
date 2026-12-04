import React, { useState, useCallback } from "react";
import {
  View,
  Text,
  FlatList,
  TouchableOpacity,
  StyleSheet,
  Alert,
} from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { Ionicons } from "@expo/vector-icons";
import { getExpenses, deleteExpense, toggleFavorite } from "../utils/storage";

export default function HomeScreen({ navigation }) {
  const [expenses, setExpenses] = useState([]);

  const loadData = async () => {
    const data = await getExpenses();
    // Sắp xếp giảm dần theo ngày (Task 1 - requirement)
    const sorted = [...data].sort((a, b) => (a.date < b.date ? 1 : -1));
    setExpenses(sorted);
  };

  // Reload mỗi khi màn hình được focus (vd sau khi thêm mới ở Add Expense)
  useFocusEffect(
    useCallback(() => {
      loadData();
    }, [])
  );

  const handleDelete = (id) => {
    Alert.alert(
      "Xác nhận xoá",
      "Bạn có chắc chắn muốn xoá khoản chi tiêu này không?",
      [
        { text: "Huỷ", style: "cancel" },
        {
          text: "Xoá",
          style: "destructive",
          onPress: async () => {
            await deleteExpense(id);
            loadData();
          },
        },
      ]
    );
  };

  const handleToggleFavorite = async (id) => {
    await toggleFavorite(id);
    loadData();
  };

  const renderItem = ({ item }) => (
    <View style={styles.card}>
      <TouchableOpacity
        style={{ flex: 1 }}
        onPress={() =>
          navigation.navigate("ExpenseDetail", { id: item.id })
        }
      >
        <Text style={styles.name}>{item.expenseName}</Text>
        <Text style={styles.amount}>{item.amount.toLocaleString()} đ</Text>
        <Text style={styles.meta}>
          {item.date} • {item.category}
        </Text>
      </TouchableOpacity>

      <TouchableOpacity onPress={() => handleToggleFavorite(item.id)}>
        <Ionicons
          name={item.isFavorite ? "heart" : "heart-outline"}
          size={24}
          color="red"
          style={{ marginHorizontal: 8 }}
        />
      </TouchableOpacity>

      <TouchableOpacity onPress={() => handleDelete(item.id)}>
        <Ionicons name="trash-outline" size={24} color="gray" />
      </TouchableOpacity>
    </View>
  );

  return (
    <View style={styles.container}>
      <View style={styles.header}>
        <Text style={styles.title}>Expense Tracker</Text>
        <TouchableOpacity
          onPress={() => navigation.navigate("FavoriteExpenses")}
        >
          <Ionicons name="heart-circle-outline" size={30} color="tomato" />
        </TouchableOpacity>
      </View>

      <FlatList
        data={expenses}
        keyExtractor={(item) => item.id}
        renderItem={renderItem}
        ListEmptyComponent={
          <Text style={styles.empty}>Chưa có khoản chi tiêu nào.</Text>
        }
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16, backgroundColor: "#fff" },
  header: {
    flexDirection: "row",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: 12,
  },
  title: { fontSize: 22, fontWeight: "bold" },
  card: {
    flexDirection: "row",
    alignItems: "center",
    padding: 12,
    borderRadius: 10,
    backgroundColor: "#f5f5f5",
    marginBottom: 10,
  },
  name: { fontSize: 16, fontWeight: "600" },
  amount: { fontSize: 15, color: "#333", marginTop: 2 },
  meta: { fontSize: 12, color: "#777", marginTop: 2 },
  empty: { textAlign: "center", marginTop: 40, color: "#999" },
});
