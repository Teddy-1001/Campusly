import express from "express";

import {
  getEvents,
  getEventById,
  createEvent,
  getMyEvents,
} from "../controllers/eventController.js";

import { protect } from "../middleware/authMiddleware.js";

const eventsRouter = express.Router();

// Public browsing
eventsRouter.get("/", getEvents);
eventsRouter.get("/my-events", getMyEvents);
eventsRouter.get("/:id", getEventById);

// Authenticated student submissions
eventsRouter.post("/", protect, createEvent);

export default eventsRouter;