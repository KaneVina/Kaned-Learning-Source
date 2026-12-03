import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../context/AuthContext";

export default function Navbar() {
  const { isAuthenticated, isAdmin, user, logout } = useAuth();
  const navigate = useNavigate();

  const handleLogout = () => {
    logout();
    navigate("/signin");
  };

  return (
    <nav className="navbar navbar-expand navbar-dark bg-dark px-3">
      <Link className="navbar-brand fw-bold" to="/">
        BUG REPORT MANAGEMENT
      </Link>
      <div className="ms-auto d-flex align-items-center gap-3">
        {isAuthenticated && (
          <>
            <Link className="nav-link text-white-50" to="/reports">
              Reports
            </Link>
            {isAdmin && (
              <Link className="nav-link text-white-50" to="/users">
                Users
              </Link>
            )}
          </>
        )}

        {!isAuthenticated ? (
          <>
            <Link className="nav-link text-white-50" to="/signup">
              Sign up
            </Link>
            <Link className="nav-link text-white fw-semibold" to="/signin">
              Sign in
            </Link>
          </>
        ) : (
          <>
            <span className="text-white-50 small">{user?.email}</span>
            <button
              className="btn btn-outline-light btn-sm"
              onClick={handleLogout}
            >
              Logout
            </button>
          </>
        )}
      </div>
    </nav>
  );
}
