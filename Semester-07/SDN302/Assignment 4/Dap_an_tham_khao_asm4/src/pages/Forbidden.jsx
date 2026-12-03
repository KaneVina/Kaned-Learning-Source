import { Link } from "react-router-dom";

export default function Forbidden() {
  return (
    <div className="container text-center py-5">
      <h1 className="display-4 fw-bold text-danger">403</h1>
      <p className="lead">Forbidden - Admin access only.</p>
      <Link to="/reports" className="btn btn-primary mt-3">
        Back to Reports
      </Link>
    </div>
  );
}
