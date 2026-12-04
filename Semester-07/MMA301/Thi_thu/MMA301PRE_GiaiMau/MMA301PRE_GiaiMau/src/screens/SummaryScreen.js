import React, { useState, useCallback } from "react";
import { View, Text, StyleSheet, Dimensions, FlatList } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { PieChart } from "react-native-chart-kit";
import { getExpenses } from "../utils/storage";

const screenWidth = Dimensions.get("window").width;
const COLORS = ["#FF6384", "#36A2EB", "#FFCE56", "#4BC0C0", "#9966FF"];

export default function SummaryScreen() {
  const [expenses, setExpenses] = useState([]);
  const [selectedCategory, setSelectedCategory] = useState(null);

  const loadData = async () => {
    const data = await getExpenses();
    setExpenses(data);
  };

  useFocusEffect(
    useCallback(() => {
      loadData();
    }, [])
  );

  // Lọc chi tiêu trong tháng hiện tại
  const now = new Date();
  const currentMonthExpenses = expenses.filter((e) => {
    const d = new Date(e.date);
    return (
      d.getMonth() === now.getMonth() && d.getFullYear() === now.getFullYear()
    );
  });

  const total = currentMonthExpenses.reduce((sum, e) => sum + e.amount, 0);

  // Group theo category
  const grouped = {};
  currentMonthExpenses.forEach((e) => {
    grouped[e.category] = (grouped[e.category] || 0) + e.amount;
  });

  const chartData = Object.keys(grouped).map((cat, index) => ({
    name: cat,
    amount: grouped[cat],
    percentage: total > 0 ? ((grouped[cat] / total) * 100).toFixed(1) : 0,
    color: COLORS[index % COLORS.length],
    legendFontColor: "#333",
    legendFontSize: 13,
  }));

  const listForSelected = selectedCategory
    ? currentMonthExpenses.filter((e) => e.category === selectedCategory)
    : [];

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Tổng quan chi tiêu</Text>
      <Text style={styles.total}>
        Tổng chi tháng này: {total.toLocaleString()} đ
      </Text>

      {chartData.length > 0 ? (
        <PieChart
          data={chartData}
          width={screenWidth - 32}
          height={220}
          chartConfig={{
            color: () => `#000`,
          }}
          accessor="amount"
          backgroundColor="transparent"
          paddingLeft="15"
          onDataPointClick={() => {}}
        />
      ) : (
        <Text style={styles.empty}>Chưa có dữ liệu tháng này.</Text>
      )}

      {/* Vì react-native-chart-kit không hỗ trợ tap từng lát mặc định,
          ta render danh sách category bên dưới để bấm chọn (tap = chọn segment) */}
      <View style={styles.legendRow}>
        {chartData.map((item) => (
          <Text
            key={item.name}
            style={[
              styles.legendItem,
              { backgroundColor: item.color },
              selectedCategory === item.name && styles.legendItemActive,
            ]}
            onPress={() => setSelectedCategory(item.name)}
          >
            {item.name} ({item.percentage}%)
          </Text>
        ))}
      </View>

      {selectedCategory && (
        <>
          <Text style={styles.subTitle}>
            Chi tiêu thuộc "{selectedCategory}"
          </Text>
          <FlatList
            data={listForSelected}
            keyExtractor={(item) => item.id}
            renderItem={({ item }) => (
              <View style={styles.expenseRow}>
                <Text>{item.expenseName}</Text>
                <Text>{item.amount.toLocaleString()} đ</Text>
              </View>
            )}
          />
        </>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16, backgroundColor: "#fff" },
  title: { fontSize: 20, fontWeight: "bold" },
  total: { fontSize: 15, color: "#555", marginVertical: 8 },
  empty: { textAlign: "center", marginTop: 20, color: "#999" },
  legendRow: { flexDirection: "row", flexWrap: "wrap", marginTop: 10 },
  legendItem: {
    color: "#fff",
    paddingVertical: 6,
    paddingHorizontal: 10,
    borderRadius: 16,
    marginRight: 8,
    marginBottom: 8,
    overflow: "hidden",
  },
  legendItemActive: { borderWidth: 2, borderColor: "#000" },
  subTitle: { fontSize: 16, fontWeight: "600", marginTop: 10, marginBottom: 6 },
  expenseRow: {
    flexDirection: "row",
    justifyContent: "space-between",
    paddingVertical: 6,
    borderBottomWidth: 1,
    borderBottomColor: "#eee",
  },
});
