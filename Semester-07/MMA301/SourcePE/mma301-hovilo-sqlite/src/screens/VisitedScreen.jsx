import React, { useState, useEffect } from 'react'
import {
  View,
  Text,
  FlatList,
  TouchableOpacity,
  SafeAreaView
} from 'react-native'
import { Ionicons } from '@expo/vector-icons'
import { getDoneItems, getPendingCount } from '../utils/itemUtils'

const VisitedScreen = ({ navigation }) => {
  const [doneItems, setDoneItems] = useState([])
  const [pendingCount, setPendingCount] = useState(0)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    loadData()
  }, [])

  useEffect(() => {
    const unsubscribe = navigation.addListener('focus', () => {
      loadData()
    })
    return unsubscribe
  }, [navigation])

  const loadData = async () => {
    setLoading(true)
    const done = await getDoneItems()
    const pending = await getPendingCount()
    setDoneItems(done)
    setPendingCount(pending)
    setLoading(false)
  }

  const renderItemCard = ({ item }) => {
    return (
      //  Copy từ card trong HomeScreen qua
      <TouchableOpacity style={{ backgroundColor: 'white', borderRadius: 12, padding: 16, marginBottom: 12, elevation: 2, shadowColor: '#000', shadowOffset: { width: 0, height: 2 }, shadowOpacity: 0.1, shadowRadius: 4, }}
        onPress={() => navigation.navigate('Detail', { item: item })}
      >
        <View style={{ position: 'relative', flexDirection: 'column', justifyContent: 'space-between', alignItems: 'flex-start', gap: 7 }}>

          {/*=========================== Liệt kê item bên trong =========================== */}
          <Text style={{ fontSize: 18, fontWeight: 'bold', color: '#333' }}>
            {item.name}
          </Text>
          <Text style={{ fontSize: 14, color: '#666', }}>
            {item.location}
          </Text>
          <Text style={{ fontSize: 12, fontWeight: '600', color: '#2196f3' }}>
            {item.type}
          </Text>
          <Text style={{ fontSize: 12, fontWeight: '600' }}>
            Rating: {item.rating}
            <Ionicons name="star" size={12} color="#ffc107" />
          </Text>
          {item.visited ? (
            <View style={{ position: 'absolute', top: 0, right: 0, flexDirection: 'row', alignItems: 'center', backgroundColor: '#e8f5e8', paddingHorizontal: 8, paddingVertical: 4, borderRadius: 12, }}>
              <Ionicons name="checkmark-circle" size={16} color="#4caf50" />
              <Text style={{ fontSize: 12, color: '#4caf50', fontWeight: '600' }}>
                Visited
              </Text>
            </View>
          ) : (
            <View style={{ position: 'absolute', top: 0, right: 0, flexDirection: 'row', alignItems: 'center', backgroundColor: '#ffebee', paddingHorizontal: 8, paddingVertical: 4, borderRadius: 12, }}>
              <Ionicons name="close-circle" size={16} color="#f44336" />
              <Text style={{ fontSize: 12, color: '#f44336', fontWeight: '600' }}>
                Not visited yet
              </Text>
            </View>
          )}

          {/* =========================================================================== */}
        </View>
      </TouchableOpacity>
      // ===================================================================================
    )
  }

  if (loading) {
    return (
      <SafeAreaView style={{ flex: 1, backgroundColor: '#f5f5f5' }}>
        <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
          <Text>Loading Items...</Text>
        </View>
      </SafeAreaView>
    )
  }

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: '#f5f5f5' }}>
      {/* Done Items List */}
      {doneItems.length === 0 ? (
        <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center', padding: 40 }}>
          <Ionicons name="location" size={64} color="#ccc" />
          <Text style={{ fontSize: 18, fontWeight: '600', color: '#666', marginTop: 16, marginBottom: 8 }}>No Items yet</Text>
          <Text style={{ fontSize: 14, color: '#999', textAlign: 'center' }}>
            Start exploring and mark Items!
          </Text>
        </View>
      ) : (
        <FlatList
          data={doneItems}
          renderItem={renderItemCard}
          keyExtractor={item => item.id}
          contentContainerStyle={{ padding: 16 }}
          showsVerticalScrollIndicator={false}
        />
      )}

      {/* Pending Count Footer */}
      <View style={{ backgroundColor: 'white', borderTopWidth: 1, borderTopColor: '#e0e0e0', padding: 16 }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'center' }}>
          <Ionicons name="location-outline" size={20} color="#666" />
          <Text style={{ fontSize: 16, color: '#666', marginLeft: 8, fontWeight: '500' }}>
            {pendingCount} Items remaining to visit
          </Text>
        </View>
      </View>
    </SafeAreaView>
  )
}

export default VisitedScreen