import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import pool from "../config/db.js";
import { configDotenv } from "dotenv";
configDotenv()

export const register = async (req, res) => {
  try {
    const {
      fullName,
      email,
      password,
      university,
      course,
      yearOfStudy,
    } = req.body;

    // 1. Check required fields
    if (
      !fullName ||
      !email ||
      !password ||
      !university ||
      !course ||
      !yearOfStudy
    ) {
      return res.status(400).json({
        success: false,
        message: "All fields are required",
      });
    }

    const normalizedEmail = email.trim().toLowerCase();

    // 2. Check if email already exists
    const existingUser = await pool.query(
      "SELECT id FROM users WHERE email = $1",
      [normalizedEmail]
    );

    if (existingUser.rows.length > 0) {
      return res.status(409).json({
        success: false,
        message: "An account with this email already exists",
      });
    }

    // 3. Hash password
    const passwordHash = await bcrypt.hash(password, 12);

    // 4. Create user
    const result = await pool.query(
      `
      INSERT INTO users
      (
        full_name,
        email,
        password_hash,
        university,
        course,
        year_of_study
      )
      VALUES ($1, $2, $3, $4, $5, $6)
      RETURNING
        id,
        full_name,
        email,
        university,
        course,
        year_of_study,
        role,
        is_verified,
        created_at
      `,
      [
        fullName.trim(),
        normalizedEmail,
        passwordHash,
        university,
        course.trim(),
        yearOfStudy,
      ]
    );

    const user = result.rows[0];

    return res.status(201).json({
      success: true,
      message: "Account created successfully",
      user,
    });
  } catch (error) {
    console.error("Registration error:", error);

    return res.status(500).json({
      success: false,
      message: "Something went wrong while creating your account",
    });
  }
};


export const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    console.log("\n========== LOGIN DEBUG ==========");
    console.log("1. Login request received");
    console.log("Email:", email);

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: "Email and password are required",
      });
    }

    const normalizedEmail = email.trim().toLowerCase();

    // Find user
    console.log("2. Searching for user...");

    const result = await pool.query(
      "SELECT * FROM users WHERE email = $1",
      [normalizedEmail]
    );

    console.log("3. Database query completed");
    console.log("Users found:", result.rows.length);

    if (result.rows.length === 0) {
      console.log("User does not exist");

      return res.status(401).json({
        success: false,
        message: "Invalid email or password",
      });
    }

    const user = result.rows[0];

    console.log("4. User found");
    console.log("User ID:", user.id);
    console.log("Verified:", user.is_verified);
    console.log("Password hash exists:", !!user.password_hash);

    // Compare password
    console.log("5. Comparing passwords...");

    const passwordMatches = await bcrypt.compare(
      password,
      user.password_hash
    );

    console.log("6. Password comparison completed");
    console.log("Password matches:", passwordMatches);

    if (!passwordMatches) {
      return res.status(401).json({
        success: false,
        message: "Invalid email or password",
      });
    }

    // Verify email
    if (!user.is_verified) {
      console.log("7. Email not verified");

      return res.status(403).json({
        success: false,
        message: "Please verify your university email first",
      });
    }

    // Generate JWT
    console.log("8. Generating JWT...");

    const token = jwt.sign(
      {
        id: user.id,
        role: user.role,
      },
      process.env.JWT_SECRET,
      {
        expiresIn: "7d",
      }
    );

    console.log("9. JWT generated successfully");

    delete user.password_hash;

    console.log("10. Login successful");
    console.log("================================\n");

    return res.status(200).json({
      success: true,
      message: "Login successful",
      token,
      user,
    });

  } catch (error) {
    console.error("\n========== LOGIN ERROR ==========");
    console.error(error.stack);
    console.error("=================================\n");

    return res.status(500).json({
      success: false,
      message: "Something went wrong while logging in",
      error: error.message,
    });
  }
};