import { Navigate, Route, Routes } from "react-router-dom";
import Navbar from "./components/Navbar";
import ProtectedRoute from "./routes/ProtectedRoute";
import AdminRoute from "./routes/AdminRoute";

import SignUp from "./pages/SignUp";
import SignIn from "./pages/SignIn";
import Reports from "./pages/Reports";
import Users from "./pages/Users";
import Forbidden from "./pages/Forbidden";
import NotFound from "./pages/NotFound";

function App() {
  return (
    <>
      <Navbar />
      <Routes>
        <Route path="/" element={<Navigate to="/signin" replace />} />
        <Route path="/signup" element={<SignUp />} />
        <Route path="/signin" element={<SignIn />} />
        <Route path="/forbidden" element={<Forbidden />} />
        <Route element={<ProtectedRoute />}>
          <Route path="/reports" element={<Reports />} />
        </Route>

        {/* cua admin */}
        <Route element={<AdminRoute />}>
          <Route path="/users" element={<Users />} />
        </Route>

        {/* trang loi */}
        <Route path="*" element={<NotFound />} />
      </Routes>
    </>
  );
}

export default App;
