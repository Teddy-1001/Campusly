import express from "express";
import cors from "cors";
import authRouter from "./src/routes/authRoutes.js";
import { configDotenv } from "dotenv";
import eventsRouter from "./src/routes/eventRoutes.js";
import noteRouter from "./src/routes/noteRoutes.js";
import adminRouter from "./src/routes/adminRoutes.js";
configDotenv()

const app = express();

const PORT = process.env.PORT || 3200;

app.use(
  cors({
    origin: true,
    credentials: true,
  })
);

app.use(express.json());

app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "Campusly API is running",
  });
});

app.use("/api/auth", authRouter);
app.use("/api/events", eventsRouter);
app.use("/api/notes", noteRouter);
app.use("/api/admin", adminRouter);

app.listen(PORT,'0.0.0.0', () => {
  console.log(`Campusly API running on port ${PORT}`);
});