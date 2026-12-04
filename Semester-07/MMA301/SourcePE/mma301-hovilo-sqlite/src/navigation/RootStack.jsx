import { createNativeStackNavigator } from '@react-navigation/native-stack';
import MainTabs from './MainTabs';
import DetailScreen from '../screens/DetailScreen';
import AddScreen from '../screens/AddScreen';

const Stack = createNativeStackNavigator();

function RootStack() {
  return (
    <Stack.Navigator>
      <Stack.Screen
        name="MainTabs"
        component={MainTabs}
        options={{
          headerShown: false
        }}
      />
      <Stack.Screen
        name="Detail"
        component={DetailScreen}
        options={{
          headerShown: false
        }}
      />
      <Stack.Screen
        name="Add"
        component={AddScreen}
        options={{
          headerShown: false
        }}
      />
    </Stack.Navigator>
  );
}

export default RootStack