import { StatusBar } from 'expo-status-bar';
import { NavigationContainer } from '@react-navigation/native';
import RootStack from './src/navigation/RootStack';
import { useEffect } from 'react';
import { initDatabase } from './src/utils/db';


export default function App() {
  useEffect(() => {
    initDatabase().catch(console.error);
  }, []);
  return (
    <NavigationContainer>
      <RootStack />
      <StatusBar style="auto" />
    </NavigationContainer>
  );
}

