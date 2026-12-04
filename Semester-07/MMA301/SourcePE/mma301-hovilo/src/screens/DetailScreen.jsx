import React, { useState, useEffect } from 'react'
import {
  View,
  Text,
  TextInput,
  TouchableOpacity,
  SafeAreaView,
  ScrollView,
  Alert
} from 'react-native'
import { Ionicons } from '@expo/vector-icons'
import { updateItem, validateItem, deleteItem } from '../utils/itemUtils'

const DetailScreen = ({ route, navigation }) => {
  const { item } = route.params
  const [isEditing, setIsEditing] = useState(false)
  // ======== sửa các field trong form ==============
  const [formData, setFormData] = useState({
    // name: item.name,
    // location: item.location,
    // type: item.type,
    // rating: item.rating,
    // visited: item.visited
  })
  // ===============================================
  const [errors, setErrors] = useState({})
  const [loading, setLoading] = useState(false)

  const handleInputChange = (field, value) => {
    setFormData(prev => ({
      ...prev,
      [field]: value
    }))
    // Clear error when user starts typing
    if (errors[field]) {
      setErrors(prev => ({
        ...prev,
        [field]: null
      }))
    }
  }

  const handleUpdate = async () => {
    // ===== Validate form data - có thể bỏ ===========
    const validation = validateItem(formData)

    if (!validation.isValid) {
      setErrors(validation.errors)
      return
    }
    // =================================================

    setLoading(true)

    try {
      const success = await updateItem(item.id, formData)

      if (success) {
        setIsEditing(false)
        Alert.alert('Success', 'Item updated successfully!')
      } else {
        Alert.alert('Error', 'Failed to update item. Please try again.')
      }
    } catch (error) {
      Alert.alert('Error', 'An unexpected error occurred.')
    } finally {
      setLoading(false)
    }
  }

  // Sửa toàn bộ biến visited thành tên khác, biến boolean
  const handleMark = async () => {
    const newVisitedStatus = !formData.visited

    Alert.alert(
      newVisitedStatus ? 'Mark as Visited' : 'Mark as Unvisited',
      `Are you sure you want to mark "${item.name}" as ${newVisitedStatus ? 'visited' : 'unvisited'}?`,
      [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Confirm',
          onPress: async () => {
            const success = await updateItem(item.id, {
              ...formData,
              visited: newVisitedStatus
            })

            if (success) {
              setFormData(prev => ({ ...prev, visited: newVisitedStatus }))
              Alert.alert('Success', `Item marked as ${newVisitedStatus ? 'visited' : 'unvisited'}!`)
            } else {
              Alert.alert('Error', 'Failed to update item status.')
            }
          }
        }
      ]
    )
  }
  //  ==================================

  const handleDelete = async () => {
    Alert.alert(
      'Delete Item',
      `Are you sure you want to delete "${item.name}"? This action cannot be undone.`,
      [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Delete',
          style: 'destructive',
          onPress: async () => {
            const success = await deleteItem(item.id)

            if (success) {
              Alert.alert(
                'Success',
                'Item deleted successfully!',
                [
                  {
                    text: 'OK',
                    onPress: () => navigation.goBack()
                  }
                ]
              )
            } else {
              Alert.alert('Error', 'Failed to delete item.')
            }
          }
        }
      ]
    )
  }


  //================================== Render chính =======================================
  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: '#f5f5f5' }}>
      <ScrollView style={{ flexGrow: 1 }}>
        {/* Header */}
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', backgroundColor: 'white', padding: 16, borderBottomWidth: 1, borderBottomColor: '#e0e0e0' }}>
          <TouchableOpacity onPress={() => navigation.goBack()} style={{ padding: 8 }}   >
            <Ionicons name="arrow-back" size={24} color="#2196f3" />
          </TouchableOpacity>
          <Text style={{ fontSize: 18, fontWeight: '600', color: '#333', flex: 1, textAlign: 'center' }}>
            {isEditing ? 'Edit Item' : 'Item Details'}
          </Text>
          <View style={{ width: 40 }} />
        </View>

        {/* ================================== Sửa các field trong form này ================================== */}
        {/* Item Info */}
        <View style={{ padding: 16 }}>
          {/* ID - Read Only */}
          <View style={{ marginBottom: 16 }}>
            <Text style={{ fontSize: 16, fontWeight: '600', color: '#333', marginBottom: 8 }}>ID</Text>
            <View style={{ borderWidth: 1, borderColor: '#ddd', borderRadius: 8, padding: 12, backgroundColor: '#f9f9f9' }}>
              <Text style={{ fontSize: 16, color: '#666' }}>{item.id}</Text>
            </View>
          </View>

          {/* Name Input */}
          <View style={{ marginBottom: 16 }}>
            <Text style={{ fontSize: 16, fontWeight: '600', color: '#333', marginBottom: 8 }}>Item Name *</Text>
            {isEditing ? (
              <TextInput
                style={[{ borderWidth: 1, borderColor: '#ddd', borderRadius: 8, padding: 12, fontSize: 16, backgroundColor: 'white' }, errors.name && { borderColor: '#ff4444' }]}
                value={formData.name}
                onChangeText={(value) => handleInputChange('name', value)}
                placeholder="Enter Item name"
                placeholderTextColor="#999"
              />
            ) : (
              <View style={{ borderWidth: 1, borderColor: '#ddd', borderRadius: 8, padding: 12, backgroundColor: 'white' }}>
                <Text style={{ fontSize: 16, color: '#333' }}>{formData.name}</Text>
              </View>
            )}
            {errors.name && <Text style={{ color: '#ff4444', fontSize: 12, marginTop: 4 }}>{errors.name}</Text>}
          </View>


          {/* Input dạng số */}
          <View style={{ marginBottom: 16 }}>
            <Text style={{ fontSize: 16, fontWeight: '600', color: '#333', marginBottom: 8 }}>Rating *</Text>
            {isEditing ? (
              <TextInput
                style={[{ borderWidth: 1, borderColor: '#ddd', borderRadius: 8, padding: 12, fontSize: 16, backgroundColor: 'white' }, errors.rating && { borderColor: '#ff4444' }]}
                value={formData.rating?.toString()}
                onChangeText={(text) => {
                  const onlyNumber = text.replace(/[^0-9]/g, "");
                  handleInputChange('rating', onlyNumber ? parseInt(onlyNumber) : '');
                }}
                placeholder="Enter rating (1-5)"
                placeholderTextColor="#999"
                keyboardType="numeric"
                maxLength={1}
              />
            ) : (
              <View style={{ borderWidth: 1, borderColor: '#ddd', borderRadius: 8, padding: 12, backgroundColor: 'white' }}>
                <Text style={{ fontSize: 16, color: '#333' }}>{formData.rating}/5</Text>
              </View>
            )}
            {errors.rating && <Text style={{ color: '#ff4444', fontSize: 12, marginTop: 4 }}>{errors.rating}</Text>}
          </View>

          {/* Visited Status - Dạng status chữ thuần */}
          <View style={{ marginBottom: 16 }}>
            <Text style={{ fontSize: 16, fontWeight: '600', color: '#333', marginBottom: 8 }}>Status</Text>
            <Text style={[{ fontSize: 16 }, { color: formData.visited ? "#4caf50" : "#f44336" }]}>
              {formData.visited ? 'Visited' : 'Not visited yet'}
            </Text>
          </View>
          {/* =================================== cho đến đây =================================== */}
          {/* Action Buttons */}
          <View style={{ marginTop: 20 }}>
            {isEditing ? (
              <>
                {/* Update Button */}
                <TouchableOpacity
                  style={[{ flexDirection: 'row', alignItems: 'center', justifyContent: 'center', backgroundColor: '#4caf50', padding: 16, borderRadius: 8, marginBottom: 12 }, loading && { backgroundColor: '#ccc' }]}
                  onPress={handleUpdate}
                  disabled={loading}
                >
                  <Text style={{ color: 'white', fontSize: 16, fontWeight: '600' }}>
                    {loading ? 'Updating...' : 'Update Item'}
                  </Text>
                </TouchableOpacity>
              </>
            ) : (
              <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
                {/* Edit Button */}
                <TouchableOpacity
                  style={{ flex: 1, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', padding: 12, borderRadius: 8, minHeight: 44, backgroundColor: '#2196f3' }}
                  onPress={() => {
                    setIsEditing(true)
                  }}
                >
                  <Text style={{ color: 'white', fontSize: 14, fontWeight: '600', textAlign: 'center' }}>Edit</Text>
                </TouchableOpacity>

                {/* Mark Visited/Unvisited Button */}
                <TouchableOpacity
                  style={{ flex: 1, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', padding: 12, borderRadius: 8, minHeight: 44, backgroundColor: '#4caf50' }}
                  onPress={handleMark}
                >
                  <Text style={{ color: 'white', fontSize: 14, fontWeight: '600', textAlign: 'center' }}>
                    {formData.visited ? 'Mark Unvisited' : 'Mark Visited'}
                  </Text>
                </TouchableOpacity>

                {/* Delete Button */}
                <TouchableOpacity
                  style={{ flex: 1, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', padding: 12, borderRadius: 8, minHeight: 44, backgroundColor: '#ff4444' }}
                  onPress={handleDelete}
                >
                  <Text style={{ color: 'white', fontSize: 14, fontWeight: '600', textAlign: 'center' }}>Delete</Text>
                </TouchableOpacity>
              </View>
            )}
          </View>
        </View>
      </ScrollView>
    </SafeAreaView>
  )
}

export default DetailScreen