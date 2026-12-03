import { createContext, useContext, useEffect, useState } from "react";
import { decodeToken, isTokenExpired } from "../utils/jwt";

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [token, setToken] = useState(() => localStorage.getItem("token"));
  const [user, setUser] = useState(() => {
    const savedToken = localStorage.getItem("token");
    if (!savedToken) return null;
    const decoded = decodeToken(savedToken);
    if (!decoded || isTokenExpired(decoded)) {
      localStorage.removeItem("token");
      return null;
    }
    return decoded; // { id, email, role, iat, exp }
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Runs once on app load to validate any existing token
    if (token) {
      const decoded = decodeToken(token);
      if (!decoded || isTokenExpired(decoded)) {
        logout();
      } else {
        setUser(decoded);
      }
    }
    setLoading(false);
  }, []);

  const login = (newToken) => {
    localStorage.setItem("token", newToken);
    setToken(newToken);
    setUser(decodeToken(newToken));
  };

  const logout = () => {
    localStorage.removeItem("token");
    setToken(null);
    setUser(null);
  };

  const isAuthenticated = !!token && !!user;
  const isAdmin = user?.role === "admin";

  return (
    <AuthContext.Provider
      value={{ token, user, login, logout, isAuthenticated, isAdmin, loading }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error("useAuth must be used within an AuthProvider");
  }
  return context;
}
