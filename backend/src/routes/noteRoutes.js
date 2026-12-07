import express from "express";

import {
    uploadNote,
    getMyNotes,
    getExploreNotes,
    deleteNote,
    getNoteViewUrl,
} from "../controllers/noteController.js";

import { protect } from "../middleware/authMiddleware.js";
import upload from "../middleware/uploadMiddleware.js";

const noteRouter = express.Router();

// Upload a PDF
noteRouter.post(
    "/upload",
    protect,
    upload.single("file"),
    uploadNote
);

// Get student's personal notes
noteRouter.get(
    "/my-notes",
    protect,
    getMyNotes
);

// Explore approved campus notes
noteRouter.get(
    "/explore",
    protect,
    getExploreNotes
);

// Delete a personal note
noteRouter.delete(
    "/:id",
    protect,
    deleteNote
);

// View a note PDF
noteRouter.get(
    "/:id/view",
    protect,
    getNoteViewUrl
);

export default noteRouter;