import { useEffect, useState } from "react";
import { getReports } from "../services/reportService";

const severityBadge = {
  low: "bg-success",
  medium: "bg-warning text-dark",
  high: "bg-danger",
};

const statusBadge = {
  open: "bg-primary",
  "in-progress": "bg-info text-dark",
  resolved: "bg-success",
  closed: "bg-secondary",
};

export default function Reports() {
  const [reports, setReports] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let isMounted = true;

    const fetchReports = async () => {
      setLoading(true);
      setError("");
      try {
        const res = await getReports();
        if (isMounted) setReports(res.data);
      } catch (err) {
        if (isMounted) setError(err.message || "Failed to load reports");
      } finally {
        if (isMounted) setLoading(false);
      }
    };

    fetchReports();
    return () => {
      isMounted = false;
    };
  }, []);

  return (
    <div className="container py-4">
      <h3 className="mb-4">My Bug Reports</h3>

      {loading && (
        <div className="d-flex align-items-center gap-2 text-muted">
          <div className="spinner-border spinner-border-sm" role="status" />
          <span>Loading reports...</span>
        </div>
      )}

      {!loading && error && (
        <div className="alert alert-danger">{error}</div>
      )}

      {!loading && !error && reports.length === 0 && (
        <div className="alert alert-info">
          No bug reports have been assigned to you yet.
        </div>
      )}

      {!loading && !error && reports.length > 0 && (
        <div className="table-responsive">
          <table className="table table-striped table-bordered align-middle">
            <thead className="table-dark">
              <tr>
                <th>Title</th>
                <th>Project</th>
                <th>Severity</th>
                <th>Status</th>
                <th>Assigned To</th>
              </tr>
            </thead>
            <tbody>
              {reports.map((report) => (
                <tr key={report._id}>
                  <td>{report.title}</td>
                  <td>{report.project}</td>
                  <td>
                    <span
                      className={`badge ${
                        severityBadge[report.severity] || "bg-secondary"
                      }`}
                    >
                      {report.severity}
                    </span>
                  </td>
                  <td>
                    <span
                      className={`badge ${
                        statusBadge[report.status] || "bg-secondary"
                      }`}
                    >
                      {report.status}
                    </span>
                  </td>
                  <td>
                    {report.assignedTo
                      ? `${report.assignedTo.username} (${report.assignedTo.email})`
                      : "Unassigned"}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
