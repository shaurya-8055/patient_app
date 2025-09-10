import React from "react";
import { BrowserRouter as Router, Routes, Route, Link } from "react-router-dom";
import DoctorDashboard from "./pages/DoctorDashboard.jsx";
import AdminPortal from "./pages/AdminPortal.jsx";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";

const q = new QueryClient();

function App() {
  return (
    <QueryClientProvider client={q}>
      <Router>
        <div className="header">
          <h1 style={{ margin: 0 }}>Telemedicine Dashboard</h1>
          <nav style={{ marginTop: 8 }}>
            <Link to="/doctor" style={{ marginRight: 12, color: "white" }}>Doctor</Link>
            <Link to="/admin" style={{ color: "white" }}>Admin</Link>
          </nav>
        </div>

        <Routes>
          <Route path="/doctor" element={<DoctorDashboard />} />
          <Route path="/admin" element={<AdminPortal />} />
          <Route path="*" element={<DoctorDashboard />} />
        </Routes>
      </Router>
    </QueryClientProvider>
  );
}

export default App;
