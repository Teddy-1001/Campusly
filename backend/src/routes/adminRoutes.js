import express from "express";

import {
  getDashboardStats,
  getAllUsers,
  verifyUser,
  updateUserRole,
  getAllEvents,
  approveEvent,
  rejectEvent,
} from "../controllers/adminController.js";

import { protect } from "../middleware/authMiddleware.js";

const adminRouter = express.Router();


// ==========================================
// ADMIN DASHBOARD
// ==========================================

adminRouter.get(
  "/dashboard",
  protect,
  getDashboardStats
);


// ==========================================
// USERS
// ==========================================

adminRouter.get(
  "/users",
  protect,
  getAllUsers
);

adminRouter.patch(
  "/users/:id/verify",
  protect,
  verifyUser
);

adminRouter.patch(
  "/users/:id/role",
  protect,
  updateUserRole
);


// ==========================================
// EVENTS
// ==========================================

adminRouter.get(
  "/events",
  protect,
  getAllEvents
);

adminRouter.patch(
  "/events/:id/approve",
  protect,
  approveEvent
);

adminRouter.patch(
  "/events/:id/reject",
  protect,
  rejectEvent
);


export default adminRouter;