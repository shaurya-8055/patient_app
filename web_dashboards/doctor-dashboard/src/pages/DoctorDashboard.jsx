import React, { useState, useEffect } from "react";
import Queue from "../components/Queue.jsx";
import PatientCard from "../components/PatientCard.jsx";
import PrescriptionForm from "../components/PrescriptionForm.jsx";
import VideoCall from "../components/VideoCall.jsx";
import { Row, Col } from "antd";
import { socket } from "../lib/socket.js";
import { fetchPatient } from "../lib/api.js";

export default function DoctorDashboard() {
  const [selected, setSelected] = useState(null);
  const [patientDetails, setPatientDetails] = useState(null);
  const doctorId = "doctor-1";

  useEffect(() => {
    // listen for appointment_ready events to auto-select
    socket.on("appointment_ready", (payload) => {
      // payload: { patientId }
      if (!payload?.patientId) return;
      setSelected({ id: payload.patientId });
      fetchPatient(payload.patientId)
        .then(setPatientDetails)
        .catch(() => {
          // fallback patient object if API fails
          setPatientDetails({
            id: payload.patientId,
            name: "Unknown",
            age: "—",
            gender: "—",
            symptoms: "N/A",
            history: "N/A",
          });
        });
    });
    return () => socket.off("appointment_ready");
  }, []);

  async function onSelectPatient(p) {
    setSelected(p);
    try {
      const data = await fetchPatient(p.id);
      setPatientDetails(data);
    }catch (err) {
  console.error("Failed to fetch patient:", err);
  setPatientDetails({
    id: p.id,
    name: p.name || "Unknown",
    age: p.age || "—",
    gender: p.gender || "—",
    symptoms: p.symptoms || "N/A",
    history: p.history || "N/A",
  });
}
  }

  return (
    <div className="container">
      <div className="header">
        <h1 style={{ margin: 0 }}>Doctor Dashboard</h1>
      </div>

      <Row gutter={[16, 16]} style={{ marginTop: 16 }}>
        <Col xs={24} md={8}>
          <Queue onSelectPatient={onSelectPatient} />
        </Col>

        <Col xs={24} md={16}>
          <PatientCard
            patient={patientDetails}
            onOpenVideo={() => {}}
          />

          <div
            style={{
              display: "grid",
              gridTemplateColumns: "1fr",
              gap: 12,
              marginTop: 12,
            }}
          >
            {(patientDetails || selected) && (
              <VideoCall
                patient={patientDetails || selected}
                doctorId={doctorId}
              />
            )}

            {(patientDetails?.id || selected?.id) && (
              <PrescriptionForm
                patientId={patientDetails?.id || selected?.id}
                onSubmitted={() => {
                  socket.emit("prescription_submitted", {
                    patientId: patientDetails?.id || selected?.id,
                  });
                }}
              />
            )}
          </div>
        </Col>
      </Row>
    </div>
  );
}
