import pool from "../config/db.js";

// GET ALL APPROVED EVENTS
export const getEvents = async (req, res) => {
  try {
    const { category, search } = req.query;

    let query = `
      SELECT
        e.*,
        u.full_name AS creator_name,
        u.role AS creator_role
      FROM events e
      LEFT JOIN users u ON e.created_by = u.id
      WHERE e.status = 'approved'
        AND e.event_date >= NOW()
    `;

    const values = [];

    if (category && category !== "All") {
      values.push(category);

      query += `
        AND e.category = $${values.length}
      `;
    }

    if (search) {
      values.push(`%${search}%`);

      query += `
        AND (
          e.title ILIKE $${values.length}
          OR e.description ILIKE $${values.length}
          OR e.venue ILIKE $${values.length}
        )
      `;
    }

    query += `
      ORDER BY e.event_date ASC
    `;

    const result = await pool.query(query, values);

    res.json({
      success: true,
      events: result.rows,
    });
  } catch (error) {
    console.error("Get events error:", error);

    res.status(500).json({
      success: false,
      message: "Unable to retrieve events",
    });
  }
};


// GET SINGLE EVENT
export const getEventById = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await pool.query(
      `
      SELECT
        e.*,
        u.full_name AS creator_name,
        u.role AS creator_role
      FROM events e
      LEFT JOIN users u ON e.created_by = u.id
      WHERE e.id = $1
        AND e.status = 'approved'
      `,
      [id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Event not found",
      });
    }

    res.json({
      success: true,
      event: result.rows[0],
    });
  } catch (error) {
    console.error("Get event error:", error);

    res.status(500).json({
      success: false,
      message: "Unable to retrieve event",
    });
  }
};


// CREATE EVENT
export const createEvent = async (req, res) => {
    console.log("create event reached")
  try {
    const {
      title,
      description,
      category,
      posterUrl,
      eventDate,
      venue,
      organizerName,
      organizerContact,
      registrationLink,
      entryFee,
    } = req.body;

    // Basic validation
    if (
      !title ||
      !description ||
      !category ||
      !eventDate ||
      !venue ||
      !organizerName
    ) {
      return res.status(400).json({
        success: false,
        message: "Please provide all required event details",
      });
    }

    // Make sure the authenticated user is still verified
    const userResult = await pool.query(
      `
      SELECT
        id,
        full_name,
        university,
        is_verified
      FROM users
      WHERE id = $1
      `,
      [req.user.id]
    );

    if (userResult.rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: "User account not found",
      });
    }

    const user = userResult.rows[0];

    if (!user.is_verified) {
      return res.status(403).json({
        success: false,
        message: "Your account must be verified before submitting events",
      });
    }

    // Validate event date
    const date = new Date(eventDate);

    if (Number.isNaN(date.getTime()) || date <= new Date()) {
      return res.status(400).json({
        success: false,
        message: "Event date must be in the future",
      });
    }

    // Validate entry fee
    const parsedEntryFee =
      entryFee === undefined ||
      entryFee === null ||
      entryFee === ""
        ? 0
        : Number(entryFee);

    if (Number.isNaN(parsedEntryFee) || parsedEntryFee < 0) {
      return res.status(400).json({
        success: false,
        message: "Entry fee must be a valid positive number",
      });
    }

    const result = await pool.query(
      `
      INSERT INTO events (
        title,
        description,
        category,
        poster_url,
        event_date,
        venue,
        organizer_name,
        organizer_contact,
        registration_link,
        entry_fee,
        university,
        created_by,
        status
      )
      VALUES (
        $1, $2, $3, $4, $5, $6,
        $7, $8, $9, $10, $11, $12, 'pending'
      )
      RETURNING *
      `,
      [
        title.trim(),
        description.trim(),
        category.trim(),
        posterUrl || null,
        date,
        venue.trim(),
        organizerName.trim(),
        organizerContact?.trim() || null,
        registrationLink?.trim() || null,
        parsedEntryFee,
        user.university,
        user.id,
      ]
    );
    console.log("Event submitted successfully. Awaiting approval.")
    res.status(201).json({
      success: true,
      message: "Event submitted successfully. Awaiting approval.",
      event: result.rows[0],
    });
  } catch (error) {
    console.error("Create event error:", error);

    res.status(500).json({
      success: false,
      message: "Unable to create event",
    });
  }
};


// GET MY EVENTS
export const getMyEvents = async (req, res) => {
  try {
    const result = await pool.query(
      `
      SELECT *
      FROM events
      WHERE created_by = $1
      ORDER BY created_at DESC
      `,
      [req.user.id]
    );

    res.json({
      success: true,
      events: result.rows,
    });
  } catch (error) {
    console.error("Get my events error:", error);

    res.status(500).json({
      success: false,
      message: "Unable to retrieve your events",
    });
  }
};