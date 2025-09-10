import React, { useEffect, useState } from "react";
import { Card, List, Button, Tag } from "antd";
// import { socket } from "../lib/socket";   // 🔒 will be used later
// import { fetchQueue } from "../lib/api";   // 🔒 will be used later

export default function Queue({ onSelectPatient }) {
  const [patients, setPatients] = useState([]);

  useEffect(() => {
    // ✅ Temporary mock data for testing
    setPatients([
      {
        id: "p1",
        name: "John Doe",
        age: 35,
        status: "waiting",
        priority: "normal",
      },
      {
        id: "p2",
        name: "Priya Sharma",
        age: 28,
        status: "waiting",
        priority: "critical",
      },
      {
        id: "p3",
        name: "Amit Verma",
        age: 42,
        status: "waiting",
        priority: "normal",
      },
    ]);

    // 🔒 Socket logic (commented for now)
    /*
    socket.on("queue_update", (data) => {
      setPatients(data || []);
    });

    fetchQueue().then((data) => setPatients(data || []));

    return () => {
      socket.off("queue_update");
    };
    */
  }, []);

  return (
    <Card title="Patient Queue" style={{ minHeight: "300px" }}>
      <List
        dataSource={patients}
        locale={{ emptyText: "No patients waiting" }}
        renderItem={(item) => (
          <List.Item
            actions={[
              <Button
                type="primary"
                size="small"
                onClick={() => onSelectPatient(item)}
              >
                Start
              </Button>,
            ]}
          >
            <List.Item.Meta
              title={
                <>
                  {item.name} ({item.age}y){" "}
                  {item.priority === "critical" && (
                    <Tag color="red">Critical</Tag>
                  )}
                </>
              }
              description={`Status: ${item.status}`}
            />
          </List.Item>
        )}
      />
    </Card>
  );
}
