import { ImageResponse } from "next/og";

export const alt = "SpikePick // VCT 2027";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function OpenGraphImage() {
  return new ImageResponse(
    (
      <div
        style={{
          alignItems: "center",
          background:
            "radial-gradient(circle at 80% 10%, rgba(255, 70, 85, 0.45), transparent 30%), linear-gradient(135deg, #0f1923 0%, #080c12 100%)",
          color: "#f7f7f7",
          display: "flex",
          flexDirection: "column",
          height: "100%",
          justifyContent: "center",
          padding: 72,
          position: "relative",
          width: "100%",
        }}
      >
        <div style={{ color: "#ff4655", display: "flex", fontSize: 28, fontWeight: 800, letterSpacing: 10 }}>
          SPIKEPICK // VCT 2027
        </div>
        <div style={{ display: "flex", fontSize: 92, fontStyle: "italic", fontWeight: 900, letterSpacing: -4, marginTop: 24 }}>
          Fantasy Valorant
        </div>
        <div style={{ color: "#b7bec8", display: "flex", fontSize: 30, marginTop: 24 }}>
          Crea tu plantilla. Compite en ligas privadas.
        </div>
        <div style={{ background: "#ff4655", bottom: 0, height: 12, left: 0, position: "absolute", width: "100%" }} />
      </div>
    ),
    size,
  );
}
