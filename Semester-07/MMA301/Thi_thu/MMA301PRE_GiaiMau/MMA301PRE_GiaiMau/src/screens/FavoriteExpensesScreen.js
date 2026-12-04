import React, { useState, useCallback } from "react";
import { View, Text, FlatList, StyleSheet } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { Ionicons } from "@expo/vector-icons";
import { getExpenses } from "../utils/storage";

export default function FavoriteExpensesScreen() {
  const [favorites, setFavorites] = useState([]);

  const loadData = async () => {
    const data = await getExpenses();
    setFavorites(data.filter((e) => e.isFavorite));
  };

  useFocusEffect(
    useCallback(() => {
      loadData();
    }, [])
  );

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Favorite Expenses</Text>
      <FlatList
        data={favorites}
        keyExtractor={(item) => item.id}
        renderItem={({ item }) => (
          <View style={styles.card}>
            <Ionicons name="heart" size={20} color="red" />
            <View style={{ marginLeft: 10 }}>
              <Text style={styles.name}>{item.expenseName}</Text>
              <Text style={styles.meta}>
                {item.amount.toLocaleString()} đ • {item.date} • {item.category}
              </Text>
            </View>
          </View>
        )}
        ListEmptyComponent={
          <Text style={styles.empty}>Chưa có khoản chi tiêu yêu thích nào.</Text>
        }
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16, backgroundColor: "#fff" },
  title: { fontSize: 20, fontWeight: "bold", marginBottom: 12 },
  card: {
    flexDirection: "row",
    alignItems: "center",
    padding: 12,
    borderRadius: 10,
    backgroundColor: "#f5f5f5",
    marginBottom: 10,
  },
  name: { fontSize: 16, fontWeight: "600" },
  meta: { fontSize: 12, color: "#777", marginTop: 2 },
  empty: { textAlign: "center", marginTop: 40, color: "#999" },
});
