import React, { useEffect, useState } from "react";
import { Card, Table, Tag } from "antd";
// import { socket } from "../lib/socket";   // 🔒 for later
// import { fetchStaff, fetchPatients } from "../lib/api";   // 🔒 for later

export default function AdminPortal() {
  const [staff, setStaff] = useState([]);
  const [patients, setPatients] = useState([]);

  useEffect(() => {
    // ✅ Mock staff data
    setStaff([
      { id: "d1", name: "Dr. Arjun Mehta", role: "Cardiologist", status: "online" },
      { id: "d2", name: "Dr. Riya Kapoor", role: "Dermatologist", status: "offline" },
      { id: "d3", name: "Nurse Suman", role: "Nurse", status: "online" },
    ]);

    // ✅ Mock patients data
    setPatients([
      { id: "p1", name: "John Doe", age: 35, condition: "Fever", status: "waiting" },
      { id: "p2", name: "Priya Sharma", age: 28, condition: "Cough", status: "in consultation" },
      { id: "p3", name: "Amit Verma", age: 42, condition: "Diabetes", status: "discharged" },
    ]);

    // 🔒 Socket / API logic for later
    /*
    fetchStaff().then(setStaff);
    fetchPatients().then(setPatients);

    socket.on("staff_update", setStaff);
    socket.on("patients_update", setPatients);

    return () => {
      socket.off("staff_update");
      socket.off("patients_update");
    };
    */
  }, []);

  const staffColumns = [
    { title: "Name", dataIndex: "name", key: "name" },
    { title: "Role", dataIndex: "role", key: "role" },
    {
      title: "Status",
      dataIndex: "status",
      key: "status",
      render: (status) =>
        status === "online" ? (
          <Tag color="green">Online</Tag>
        ) : (
          <Tag color="red">Offline</Tag>
        ),
    },
  ];

  const patientColumns = [
    { title: "Name", dataIndex: "name", key: "name" },
    { title: "Age", dataIndex: "age", key: "age" },
    { title: "Condition", dataIndex: "condition", key: "condition" },
    {
      title: "Status",
      dataIndex: "status",
      key: "status",
      render: (status) => {
        if (status === "waiting") return <Tag color="blue">Waiting</Tag>;
        if (status === "in consultation") return <Tag color="orange">In Consultation</Tag>;
        if (status === "discharged") return <Tag color="gray">Discharged</Tag>;
        return status;
      },
    },
  ];

  return (
    <div className="container">
      <div className="header">
        <h1 style={{ margin: 0 }}>Hospital Admin Portal</h1>
      </div>

      <Card title="Staff Management" style={{ marginTop: 16 }}>
        <Table rowKey="id" columns={staffColumns} dataSource={staff} pagination={false} />
      </Card>

      <Card title="Patient Management" style={{ marginTop: 16 }}>
        <Table rowKey="id" columns={patientColumns} dataSource={patients} pagination={false} />
      </Card>
    </div>
  );
}
