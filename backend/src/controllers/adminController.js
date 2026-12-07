import pool from "../config/db.js";

// ==========================================
// ADMIN AUTHORIZATION
// ==========================================

const getAdmin = async (req, res) => {
  const result = await pool.query(
    `
    SELECT id, role, university
    FROM users
    WHERE id = $1
    `,
    [req.user.id]
  );

  if (result.rows.length === 0) {
    res.status(401).json({
      success: false,
      message: "Admin account not found",
    });

    return null;
  }

  const admin = result.rows[0];

  if (!["admin", "super_admin"].includes(admin.role)) {
    res.status(403).json({
      success: false,
      message: "You are not authorized to perform this action",
    });

    return null;
  }

  return admin;
};


// ==========================================
// 1. GET DASHBOARD STATISTICS
// ==========================================

export const getDashboardStats = async (req, res) => {
  try {
    const admin = await getAdmin(req, res);

    if (!admin) return;

    const values = [];
    let userCondition = "";
    let eventCondition = "";

    if (admin.role !== "super_admin") {
      values.push(admin.university);

      userCondition = `WHERE university = $1`;
      eventCondition = `WHERE university = $1`;
    }

    const [usersResult, eventsResult] = await Promise.all([
      pool.query(
        `
        SELECT
          COUNT(*)::int AS total_users,
          COUNT(*) FILTER (
            WHERE is_verified = true
          )::int AS verified_users,
          COUNT(*) FILTER (
            WHERE is_verified = false
          )::int AS pending_users
        FROM users
        ${userCondition}
        `,
        values
      ),

      pool.query(
        `
        SELECT
          COUNT(*)::int AS total_events,
          COUNT(*) FILTER (
            WHERE status = 'pending'
          )::int AS pending_events,
          COUNT(*) FILTER (
            WHERE status = 'approved'
          )::int AS approved_events,
          COUNT(*) FILTER (
            WHERE status = 'rejected'
          )::int AS rejected_events
        FROM events
        ${eventCondition}
        `,
        values
      ),
    ]);

    return res.status(200).json({
      success: true,
      data: {
        ...usersResult.rows[0],
        ...eventsResult.rows[0],
      },
    });

  } catch (error) {
    console.error("Admin dashboard error:", error);

    return res.status(500).json({
      success: false,
      message: "Unable to retrieve dashboard statistics",
    });
  }
};


// ==========================================
// 2. GET ALL USERS
// ==========================================

export const getAllUsers = async (req, res) => {
  try {
    const admin = await getAdmin(req, res);

    if (!admin) return;

    const {
      search,
      role,
      verified,
      page = 1,
      limit = 20,
    } = req.query;

    const pageNumber = Math.max(parseInt(page, 10) || 1, 1);
    const limitNumber = Math.min(
      Math.max(parseInt(limit, 10) || 20, 1),
      100
    );

    const offset = (pageNumber - 1) * limitNumber;

    const conditions = [];
    const values = [];

    if (admin.role !== "super_admin") {
      values.push(admin.university);
      conditions.push(`university = $${values.length}`);
    }

    if (search) {
      values.push(`%${search.trim()}%`);

      conditions.push(`
        (
          full_name ILIKE $${values.length}
          OR email ILIKE $${values.length}
          OR course ILIKE $${values.length}
        )
      `);
    }

    if (role) {
      values.push(role);
      conditions.push(`role = $${values.length}`);
    }

    if (verified === "true" || verified === "false") {
      values.push(verified === "true");
      conditions.push(`is_verified = $${values.length}`);
    }

    const whereClause = conditions.length
      ? `WHERE ${conditions.join(" AND ")}`
      : "";

    const countResult = await pool.query(
      `
      SELECT COUNT(*)::int AS total
      FROM users
      ${whereClause}
      `,
      values
    );

    const total = countResult.rows[0].total;

    const usersResult = await pool.query(
      `
      SELECT
        id,
        full_name,
        email,
        university,
        course,
        year_of_study,
        role,
        is_verified,
        created_at
      FROM users
      ${whereClause}
      ORDER BY created_at DESC
      LIMIT $${values.length + 1}
      OFFSET $${values.length + 2}
      `,
      [...values, limitNumber, offset]
    );

    return res.status(200).json({
      success: true,
      data: usersResult.rows,
      pagination: {
        total,
        page: pageNumber,
        limit: limitNumber,
        totalPages: Math.ceil(total / limitNumber),
      },
    });

  } catch (error) {
    console.error("Get admin users error:", error);

    return res.status(500).json({
      success: false,
      message: "Unable to retrieve users",
    });
  }
};


// ==========================================
// 3. VERIFY USER
// ==========================================

export const verifyUser = async (req, res) => {
  try {
    const admin = await getAdmin(req, res);

    if (!admin) return;

    const { id } = req.params;

    const values = [id];

    let universityCondition = "";

    if (admin.role !== "super_admin") {
      values.push(admin.university);
      universityCondition = `AND university = $2`;
    }

    const result = await pool.query(
      `
      UPDATE users
      SET is_verified = true
      WHERE id = $1
      ${universityCondition}
      RETURNING
        id,
        full_name,
        email,
        university,
        role,
        is_verified
      `,
      values
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "User not found in your university",
      });
    }

    return res.status(200).json({
      success: true,
      message: "User verified successfully",
      user: result.rows[0],
    });

  } catch (error) {
    console.error("Verify user error:", error);

    return res.status(500).json({
      success: false,
      message: "Unable to verify user",
    });
  }
};


// ==========================================
// 4. UPDATE USER ROLE
// ==========================================

export const updateUserRole = async (req, res) => {
  try {
    const admin = await getAdmin(req, res);

    if (!admin) return;

    const { id } = req.params;
    const { role } = req.body;

    const allowedRoles = [
      "student",
      "club_leader",
      "moderator",
    ];

    // Super admins can also assign admin roles.
    if (admin.role === "super_admin") {
      allowedRoles.push("admin");
    }

    if (!allowedRoles.includes(role)) {
      return res.status(400).json({
        success: false,
        message: "Invalid role assignment",
      });
    }

    const values = [id, role];

    let universityCondition = "";

    if (admin.role !== "super_admin") {
      values.push(admin.university);
      universityCondition = `AND university = $3`;
    }

    const result = await pool.query(
      `
      UPDATE users
      SET role = $2
      WHERE id = $1
      ${universityCondition}
      RETURNING
        id,
        full_name,
        email,
        university,
        role
      `,
      values
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "User not found in your university",
      });
    }

    return res.status(200).json({
      success: true,
      message: "User role updated successfully",
      user: result.rows[0],
    });

  } catch (error) {
    console.error("Update user role error:", error);

    return res.status(500).json({
      success: false,
      message: "Unable to update user role",
    });
  }
};


// ==========================================
// 5. GET ALL EVENTS FOR ADMIN
// ==========================================

export const getAllEvents = async (req, res) => {
    console.log("All events reached")
  try {
    const admin = await getAdmin(req, res);

    if (!admin) return;

    const { status, search } = req.query;

    const conditions = [];
    const values = [];

    if (admin.role !== "super_admin") {
      values.push(admin.university);
      conditions.push(`e.university = $${values.length}`);
    }

    if (status) {
      values.push(status);
      conditions.push(`e.status = $${values.length}`);
    }

    if (search) {
      values.push(`%${search.trim()}%`);

      conditions.push(`
        (
          e.title ILIKE $${values.length}
          OR e.organizer_name ILIKE $${values.length}
          OR e.venue ILIKE $${values.length}
        )
      `);
    }

    const whereClause = conditions.length
      ? `WHERE ${conditions.join(" AND ")}`
      : "";

    const result = await pool.query(
      `
      SELECT
        e.*,
        u.full_name AS creator_name,
        u.email AS creator_email,
        u.role AS creator_role
      FROM events e
      LEFT JOIN users u ON e.created_by = u.id
      ${whereClause}
      ORDER BY e.created_at DESC
      `,
      values
    );

    return res.status(200).json({
      success: true,
      events: result.rows,
    });

  } catch (error) {
    console.error("Get admin events error:", error);

    return res.status(500).json({
      success: false,
      message: "Unable to retrieve events",
    });
  }
};


// ==========================================
// 6. APPROVE EVENT
// ==========================================

export const approveEvent = async (req, res) => {
  try {
    const admin = await getAdmin(req, res);

    if (!admin) return;

    const { id } = req.params;

    const values = [id];

    let universityCondition = "";

    if (admin.role !== "super_admin") {
      values.push(admin.university);
      universityCondition = `AND university = $2`;
    }

    const result = await pool.query(
      `
      UPDATE events
      SET status = 'approved'
      WHERE id = $1
      ${universityCondition}
      RETURNING *
      `,
      values
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Event not found in your university",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Event approved successfully",
      event: result.rows[0],
    });

  } catch (error) {
    console.error("Approve event error:", error);

    return res.status(500).json({
      success: false,
      message: "Unable to approve event",
    });
  }
};


// ==========================================
// 7. REJECT EVENT
// ==========================================

export const rejectEvent = async (req, res) => {
  try {
    const admin = await getAdmin(req, res);

    if (!admin) return;

    const { id } = req.params;

    const values = [id];

    let universityCondition = "";

    if (admin.role !== "super_admin") {
      values.push(admin.university);
      universityCondition = `AND university = $2`;
    }

    const result = await pool.query(
      `
      UPDATE events
      SET status = 'rejected'
      WHERE id = $1
      ${universityCondition}
      RETURNING *
      `,
      values
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Event not found in your university",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Event rejected successfully",
      event: result.rows[0],
    });

  } catch (error) {
    console.error("Reject event error:", error);

    return res.status(500).json({
      success: false,
      message: "Unable to reject event",
    });
  }
};