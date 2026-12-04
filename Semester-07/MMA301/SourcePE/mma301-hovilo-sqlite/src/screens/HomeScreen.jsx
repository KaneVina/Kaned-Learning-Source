import React, { useState, useEffect } from 'react'
import {
  View,
  Text,
  FlatList,
  TouchableOpacity,
  SafeAreaView,
  Alert,
  Image
} from 'react-native'
import { Ionicons } from '@expo/vector-icons'
import { getAllItems, deleteItem } from '../utils/itemUtils'

const HomeScreen = ({ navigation }) => {
  const [items, setItems] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    loadItems()
  }, [])

  useEffect(() => {
    const unsubscribe = navigation.addListener('focus', () => {
      loadItems()
    })
    return unsubscribe
  }, [navigation])

  const loadItems = async () => {
    setLoading(true)
    const data = await getAllItems()
    setItems(data)
    setLoading(false)
  }

  const renderItemCard = ({ item }) => {
    return (
      <TouchableOpacity style={{ backgroundColor: 'white', borderRadius: 12, padding: 16, marginBottom: 12, elevation: 2, shadowColor: '#000', shadowOffset: { width: 0, height: 2 }, shadowOpacity: 0.1, shadowRadius: 4, }}
        onPress={() => navigation.navigate('Detail', { item: item })}
      >
        <View style={{ position: 'relative', flexDirection: 'column', justifyContent: 'space-between', alignItems: 'flex-start', gap: 7 }}>

          {/*=========================== Liệt kê item bên trong =========================== */}
          {/* Text thường */}
          <Text style={{ fontSize: 18, fontWeight: 'bold', color: '#333' }}>
            {item.name}
          </Text>       
          {/* Label góc trên phải, sửa điều kiện */}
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
    )
  }

  if (loading) {
    return (
      <SafeAreaView style={{
        flex: 1,
        backgroundColor: '#f5f5f5',
      }}>
        <View style={{
          flex: 1,
          justifyContent: 'center',
          alignItems: 'center',
        }}>
          <Text>Loading...</Text>
        </View>
      </SafeAreaView>
    )
  }

  return (
    <SafeAreaView style={{
      flex: 1,
      backgroundColor: '#f5f5f5',
    }}>
      {/*================ sửa banner ================ */}
      <View style={{ width: '100%', height: '20%' }}>
        <Image
          source={require('../assets/banner.png')}
          style={{ width: '100%', height: '100%' }}
          resizeMode="contain"
        />
      </View>
      {/* ============================================= */}

      {/* Add Button */}
      <TouchableOpacity
        style={{
          flexDirection: 'row',
          alignItems: 'center',
          justifyContent: 'center',
          backgroundColor: '#4caf50',
          margin: 16,
          padding: 12,
          borderRadius: 8,
        }}
        onPress={() => navigation.navigate('Add')}
      >
        <Ionicons name="add" size={24} color="white" />
        <Text style={{
          color: 'white',
          fontSize: 16,
          fontWeight: '600',
          marginLeft: 8,
        }}>Add New Item</Text>
      </TouchableOpacity>

      {/* Items List */}
      {items.length === 0 ? (
        <View style={{
          flex: 1,
          justifyContent: 'center',
          alignItems: 'center',
          padding: 40,
        }}>
          <Ionicons name="location" size={64} color="#ccc" />
          <Text style={{
            fontSize: 18,
            fontWeight: '600',
            color: '#666',
            marginTop: 16,
            marginBottom: 8,
          }}>No items yet</Text>
          <Text style={{
            fontSize: 14,
            color: '#999',
            textAlign: 'center',
          }}>Add your first favorite item!</Text>
        </View>
      ) : (
        <FlatList
          data={items}
          renderItem={renderItemCard}
          keyExtractor={item => item.id}
          contentContainerStyle={{
            padding: 16,
          }}
          showsVerticalScrollIndicator={false}
        />
      )}
    </SafeAreaView>
  )
}

export default HomeScreen