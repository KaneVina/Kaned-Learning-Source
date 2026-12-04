import React, { useState } from 'react'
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
import { addItem, validateItem } from '../utils/itemUtils'

const AddScreen = ({ navigation }) => {
  // ========= sửa các field trong form ==============
  const [formData, setFormData] = useState({
    // name: '',
    // location: '',
    // type: '',
    // rating: 0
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

  const handleSubmit = async () => {
    // ====== Có thể tắt validate nếu không cần thiết ======
    const validation = validateItem(formData)

    if (!validation.isValid) {
      setErrors(validation.errors)
      return
    }
    // =================================================
    setLoading(true)

    try {
      const newItem = await addItem(formData)

      if (newItem) {
        Alert.alert(
          'Success',
          'Item added successfully!',
          [
            {
              text: 'OK',
              onPress: () => navigation.goBack()
            }
          ]
        )
      } else {
        Alert.alert('Error', 'Failed to add item. Please try again.')
      }
    } catch (error) {
      Alert.alert('Error', 'An unexpected error occurred.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: '#f5f5f5' }}>
      <ScrollView style={{ flexGrow: 1 }}>
        {/* Header */}
        <View style={{ flexDirection: 'row', alignItems: 'center', backgroundColor: 'white', padding: 16, borderBottomWidth: 1, borderBottomColor: '#e0e0e0' }}>
          <TouchableOpacity
            onPress={() => navigation.goBack()}
            style={{ padding: 8, marginRight: 8 }}
          >
            <Ionicons name="arrow-back" size={24} color="#2196f3" />
          </TouchableOpacity>
          <Text style={{ fontSize: 20, fontWeight: '600', color: '#333' }}>Add New Item</Text>
        </View>

        {/* =============================== Sửa các field trong form này ===================================== */}
        <View style={{ padding: 16 }}>
          {/* Input dạng chữ */}
          <View style={{ marginBottom: 24 }}>
            <Text style={{ fontSize: 16, fontWeight: '600', color: '#333', marginBottom: 8 }}>Item Name *</Text>
            <TextInput
              style={[{ borderWidth: 1, borderColor: '#ddd', borderRadius: 8, padding: 12, fontSize: 16, backgroundColor: 'white' }, errors.name && { borderColor: '#ff4444' }]}
              value={formData.name}
              onChangeText={(value) => handleInputChange('name', value)}
              placeholder="Enter Item name"
              placeholderTextColor="#999"
            />
            {errors.name && <Text style={{ color: '#ff4444', fontSize: 12, marginTop: 4 }}>{errors.name}</Text>}
          </View>

        

          {/* Input dạng số */}
          <View style={{ marginBottom: 24 }}>
            <Text style={{ fontSize: 16, fontWeight: '600', color: '#333', marginBottom: 8 }}>Rating *</Text>
            <TextInput
              style={[{ borderWidth: 1, borderColor: '#ddd', borderRadius: 8, padding: 12, fontSize: 16, backgroundColor: 'white' }, errors.rating && { borderColor: '#ff4444' }]}
              onChangeText={(text) => {
                const onlyNumber = text.replace(/[^0-9]/g, "");
                handleInputChange('rating', onlyNumber ? parseInt(onlyNumber) : '');
              }}
              placeholder="Enter rating (1-5)"
              placeholderTextColor="#999"
              keyboardType="numeric"
              maxLength={1}
            />
            {errors.rating && <Text style={{ color: '#ff4444', fontSize: 12, marginTop: 4 }}>{errors.rating}</Text>}
          </View>
       {/* ============================================= cho đến đây ============================================================== */}
          {/* Submit Button */}
          <TouchableOpacity
            style={[{ flexDirection: 'row', alignItems: 'center', justifyContent: 'center', backgroundColor: '#4caf50', padding: 16, borderRadius: 8, marginTop: 16 }, loading && { backgroundColor: '#ccc' }]}
            onPress={handleSubmit}
            disabled={loading}
          >
            <Ionicons
              name={loading ? "time" : "checkmark"}
              size={20}
              color="white"
            />
            <Text style={{ color: 'white', fontSize: 16, fontWeight: '600', marginLeft: 8 }}>
              {loading ? 'Adding...' : 'Add Item'}
            </Text>
          </TouchableOpacity>
        </View>
      </ScrollView>
    </SafeAreaView>
  )
}

export default AddScreen