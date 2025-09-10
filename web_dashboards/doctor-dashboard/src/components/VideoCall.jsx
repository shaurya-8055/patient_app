import React, { useEffect, useRef, useState } from "react";
import SimplePeer from "simple-peer";
import { socket } from "../lib/socket.js";
import { Button } from "antd";

export default function VideoCall({ patient, doctorId }) {
  const localVideoRef = useRef(null);
  const remoteVideoRef = useRef(null);
  const peerRef = useRef(null);
  const [started, setStarted] = useState(false);
  const [muted, setMuted] = useState(false);

  // ---- handle incoming WebRTC signal
 function handleSignal({ signal }) {
  if (!peerRef.current) return;
  peerRef.current.signal(signal);
}


  // ---- socket listener setup
  useEffect(() => {
    if (!patient?.id) return;

    const signalListener = (payload) => {
      if (payload.to !== doctorId || payload.from !== patient.id) return;
      handleSignal(payload);
    };

    socket.on("webrtc-signal", signalListener);

    return () => {
      socket.off("webrtc-signal", signalListener);
    };
  }, [patient, doctorId]);

  // ---- start call
  async function startCall() {
    if (!patient?.id) return;

    try {
      const stream = await navigator.mediaDevices.getUserMedia({
        video: true,
        audio: true,
      });

      if (localVideoRef.current) {
        localVideoRef.current.srcObject = stream;
      }

      const peer = new SimplePeer({ initiator: true, trickle: false, stream });
      peerRef.current = peer;
      setStarted(true);

      peer.on("signal", (signal) => {
        socket.emit("webrtc-signal", { to: patient.id, from: doctorId, signal });
      });

      peer.on("stream", (remoteStream) => {
        if (remoteVideoRef.current) {
          remoteVideoRef.current.srcObject = remoteStream;
        }
      });

      peer.on("error", (err) => console.error("Peer error:", err));

      peer.on("close", () => {
        cleanup();
      });
    } catch (err) {
      console.error("Failed to start call:", err);
    }
  }

  // ---- end call
  function endCall() {
    if (peerRef.current) {
      peerRef.current.destroy();
      peerRef.current = null;
    }
    cleanup();
    if (patient?.id) {
      socket.emit("webrtc-end", { to: patient.id, from: doctorId });
    }
  }

  // ---- cleanup media streams + state
  function cleanup() {
    setStarted(false);
    if (localVideoRef.current?.srcObject) {
      localVideoRef.current.srcObject.getTracks().forEach((t) => t.stop());
      localVideoRef.current.srcObject = null;
    }
    if (remoteVideoRef.current?.srcObject) {
      remoteVideoRef.current.srcObject.getTracks().forEach((t) => t.stop());
      remoteVideoRef.current.srcObject = null;
    }
  }

  // ---- toggle mute
  function toggleMute() {
    const tracks = localVideoRef.current?.srcObject?.getAudioTracks();
    if (tracks && tracks.length > 0) {
      tracks[0].enabled = !tracks[0].enabled;
      setMuted(!tracks[0].enabled);
    }
  }

  return (
    <div className="card">
      <h3>Video Consultation: {patient?.name || "No patient selected"}</h3>

      {patient?.id ? (
        <>
          <div
            style={{
              display: "grid",
              gridTemplateColumns: "1fr 1fr",
              gap: 12,
            }}
          >
            <div>
              <h4>Local</h4>
              <video
                ref={localVideoRef}
                autoPlay
                muted
                playsInline
                style={{ width: "100%", height: 200, background: "black" }}
              />
            </div>
            <div>
              <h4>Remote</h4>
              <video
                ref={remoteVideoRef}
                autoPlay
                playsInline
                style={{ width: "100%", height: 200, background: "black" }}
              />
            </div>
          </div>

          <div style={{ marginTop: 12 }}>
            {!started ? (
              <Button type="primary" onClick={startCall}>
                Start Call
              </Button>
            ) : (
              <Button danger onClick={endCall}>
                End Call
              </Button>
            )}
            <Button style={{ marginLeft: 8 }} onClick={toggleMute}>
              {muted ? "Unmute" : "Mute"}
            </Button>
          </div>
        </>
      ) : (
        <p style={{ color: "#888" }}>
          Select a patient from the queue to start a call.
        </p>
      )}
    </div>
  );
}
