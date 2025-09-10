const express = require("express");
const http = require("http");
const cors = require("cors");
const { Server } = require("socket.io");

const app = express();
app.use(cors());
app.use(express.json());

const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: "*", methods: ["GET","POST"], credentials: true }
});

io.on("connection", (socket) => {
  console.log("conn", socket.id);

  socket.on("join", ({ id }) => {
    socket.data.appId = id;
    console.log("join", id);
  });

  // forward signaling payloads: we will send payload { to, from, signal }
  socket.on("webrtc-signal", (payload) => {
    // find socket with given to
    // naive approach: broadcast to all and let client ignore if not target
    io.emit("webrtc-signal", payload);
  });

  socket.on("webrtc-end", (payload) => {
    io.emit("webrtc-end", payload);
  });

  socket.on("prescription_submitted", (payload) => {
    io.emit("prescription_submitted", payload);
  });

  socket.on("disconnect", () => {
    console.log("disconnect", socket.id);
  });
});

server.listen(4000, () => console.log("Signaling server listening on 4000"));
