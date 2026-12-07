import pool from "../config/db.js";
import cloudinary from "../config/cloudinary.js";
import { randomUUID } from "crypto";

// ==========================================
// UPLOAD NOTE
// ==========================================

export const uploadNote = async (req, res) => {
    let uploadedPublicId = null;
    console.log("Upload notes reached")

    try {
        const {
            title,
            description,
            course,
            academicYear,
            semester,
            unitName,
            noteType,
            visibility,
            pageCount,
        } = req.body;

        const file = req.file;
        const userId = req.user.id;

        // Validate required fields
        if (
            !title ||
            !course ||
            !academicYear ||
            !semester ||
            !unitName ||
            !noteType
        ) {
            return res.status(400).json({
                success: false,
                message: "Please provide all required note details.",
            });
        }

        if (!file) {
            return res.status(400).json({
                success: false,
                message: "Please upload a PDF file.",
            });
        }

        if (!["digital", "handwritten"].includes(noteType)) {
            return res.status(400).json({
                success: false,
                message: "Invalid note type.",
            });
        }

        const noteVisibility = visibility || "private";

        if (!["private", "campus"].includes(noteVisibility)) {
            return res.status(400).json({
                success: false,
                message: "Invalid note visibility.",
            });
        }

        // Verify the actual PDF signature
        if (file.buffer.subarray(0, 5).toString() !== "%PDF-") {
            return res.status(400).json({
                success: false,
                message: "The uploaded file is not a valid PDF.",
            });
        }

        // Confirm the student is verified
        const userResult = await pool.query(
            `SELECT id, is_verified
             FROM users
             WHERE id = $1`,
            [userId]
        );

        if (
            userResult.rows.length === 0 ||
            !userResult.rows[0].is_verified
        ) {
            return res.status(403).json({
                success: false,
                message: "Only verified students can upload notes.",
            });
        }

        // Generate a unique filename
        const fileName = `${randomUUID()}.pdf`;

        // Upload PDF to Cloudinary
        const uploadResult = await new Promise((resolve, reject) => {
            const stream = cloudinary.uploader.upload_stream(
                {
                    resource_type: "raw",
                    type: "authenticated",
                    folder: "campusly/notes",
                    public_id: fileName.replace(".pdf", ""),
                    format: "pdf",
                },
                (error, result) => {
                    if (error) {
                        reject(error);
                    } else {
                        resolve(result);
                    }
                }
            );

            stream.end(file.buffer);
        });

        uploadedPublicId = uploadResult.public_id;

        // Save note information in PostgreSQL
        const result = await pool.query(
            `INSERT INTO notes (
                title,
                description,
                course,
                academic_year,
                semester,
                unit_name,
                note_type,
                file_name,
                file_url,
                public_id,
                file_size,
                page_count,
                visibility,
                status,
                created_by
            )
            VALUES (
                $1, $2, $3, $4, $5,
                $6, $7, $8, $9, $10,
                $11, $12, $13, 'pending', $14
            )
            RETURNING *`,
            [
                title.trim(),
                description || null,
                course,
                academicYear,
                semester,
                unitName,
                noteType,
                file.originalname,
                uploadResult.secure_url,
                uploadResult.public_id,
                file.size,
                Math.max(1, parseInt(pageCount, 10) || 1),
                noteVisibility,
                userId,
            ]
        );

        return res.status(201).json({
            success: true,
            message: "Notes uploaded successfully. Awaiting approval.",
            note: result.rows[0],
        });

    } catch (error) {
        console.error("Upload note error:", error);

        // Remove Cloudinary file if database insertion fails
        if (uploadedPublicId) {
            try {
                await cloudinary.uploader.destroy(uploadedPublicId, {
                    resource_type: "raw",
                    type: "authenticated",
                });
            } catch (cleanupError) {
                console.error("Cloudinary cleanup error:", cleanupError);
            }
        }

        return res.status(500).json({
            success: false,
            message: "Something went wrong while uploading your notes.",
        });
    }
};


// ==========================================
// GET MY NOTES
// ==========================================

export const getMyNotes = async (req, res) => {
    try {
        const userId = req.user.id;

        const result = await pool.query(
            `SELECT *
             FROM notes
             WHERE created_by = $1
             ORDER BY created_at DESC`,
            [userId]
        );

        return res.status(200).json({
            success: true,
            count: result.rows.length,
            notes: result.rows,
        });

    } catch (error) {
        console.error("Get my notes error:", error);

        return res.status(500).json({
            success: false,
            message: "Unable to retrieve your notes.",
        });
    }
};


// ==========================================
// EXPLORE CAMPUS NOTES
// ==========================================

export const getExploreNotes = async (req, res) => {
    try {
        const {
            course,
            academicYear,
            semester,
            unit,
            search,
        } = req.query;

        const conditions = [
            "n.visibility = 'campus'",
            "n.status = 'approved'",
        ];

        const values = [];

        if (course) {
            values.push(course);
            conditions.push(`n.course = $${values.length}`);
        }

        if (academicYear) {
            values.push(academicYear);
            conditions.push(`n.academic_year = $${values.length}`);
        }

        if (semester) {
            values.push(semester);
            conditions.push(`n.semester = $${values.length}`);
        }

        if (unit) {
            values.push(unit);
            conditions.push(`n.unit_name ILIKE $${values.length}`);
        }

        if (search) {
            values.push(`%${search}%`);
            conditions.push(
                `(n.title ILIKE $${values.length}
                OR n.unit_name ILIKE $${values.length}
                OR n.description ILIKE $${values.length})`
            );
        }

        const result = await pool.query(
            `SELECT
                n.id,
                n.title,
                n.description,
                n.course,
                n.academic_year,
                n.semester,
                n.unit_name,
                n.note_type,
                n.file_name,
                n.file_size,
                n.page_count,
                n.created_at,
                u.full_name AS uploader_name

             FROM notes n

             LEFT JOIN users u
                ON n.created_by = u.id

             WHERE ${conditions.join(" AND ")}

             ORDER BY n.created_at DESC`,
            values
        );

        return res.status(200).json({
            success: true,
            count: result.rows.length,
            notes: result.rows,
        });

    } catch (error) {
        console.error("Explore notes error:", error);

        return res.status(500).json({
            success: false,
            message: "Unable to retrieve campus notes.",
        });
    }
};


// ==========================================
// DELETE MY NOTE
// ==========================================

export const deleteNote = async (req, res) => {
    try {
        const userId = req.user.id;
        const { id } = req.params;

        const result = await pool.query(
            `SELECT *
             FROM notes
             WHERE id = $1 AND created_by = $2`,
            [id, userId]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                success: false,
                message: "Note not found or you do not own this note.",
            });
        }

        const note = result.rows[0];

        // Delete from Cloudinary
        await cloudinary.uploader.destroy(note.public_id, {
            resource_type: "raw",
            type: "authenticated",
        });

        // Delete from PostgreSQL
        await pool.query(
            `DELETE FROM notes
             WHERE id = $1 AND created_by = $2`,
            [id, userId]
        );

        return res.status(200).json({
            success: true,
            message: "Note deleted successfully.",
        });

    } catch (error) {
        console.error("Delete note error:", error);

        return res.status(500).json({
            success: false,
            message: "Unable to delete note.",
        });
    }
};

// ==========================================
// GET NOTE PDF VIEW URL
// ==========================================

export const getNoteViewUrl = async (req, res) => {
    try {
        const { id } = req.params;
        const userId = req.user.id;

        // Find the requested note
        const result = await pool.query(
            `SELECT
                id,
                title,
                public_id,
                visibility,
                status,
                created_by
             FROM notes
             WHERE id = $1`,
            [id]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                success: false,
                message: "Note not found.",
            });
        }

        const note = result.rows[0];

        // Check whether the student owns this note
        const isOwner = String(note.created_by) === String(userId);

        // Campus notes must be approved before other students can view them
        const isPublicCampusNote =
            note.visibility === "campus" &&
            note.status === "approved";

        if (!isOwner && !isPublicCampusNote) {
            return res.status(403).json({
                success: false,
                message: "You are not allowed to view this note.",
            });
        }

        // Generate a temporary signed Cloudinary URL
        const expiresAt = Math.floor(Date.now() / 1000) + 600;

        const pdfUrl = cloudinary.utils.private_download_url(
            note.public_id,
            "pdf",
            {
                resource_type: "raw",
                type: "authenticated",
                expires_at: expiresAt,
                attachment: false,
            }
        );

        return res.status(200).json({
            success: true,
            url: pdfUrl,
            note: {
                id: note.id,
                title: note.title,
            },
        });

    } catch (error) {
        console.error("Get note view URL error:", error);

        return res.status(500).json({
            success: false,
            message: "Unable to open this note.",
        });
    }
};