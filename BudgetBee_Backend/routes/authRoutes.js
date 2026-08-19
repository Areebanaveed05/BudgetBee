const express = require("express");

const router = express.Router();

// ============================================================
// MIDDLEWARE
// ============================================================

const authMiddleware = require("../middleware/authMiddleware");

// ============================================================
// CONTROLLERS
// ============================================================

const {
  registerUser,
  loginUser,
  getProfile,
  updateProfile,
  changePassword,
} = require("../controllers/authController");

// ============================================================
// AUTH ROUTES
// ============================================================

// Register
router.post(
  "/register",
  registerUser
);

// Login
router.post(
  "/login",
  loginUser
);

// ============================================================
// PROFILE ROUTES
// ============================================================

// Get logged-in user's profile
router.get(
  "/profile",
  authMiddleware,
  getProfile
);

// Update logged-in user's profile
router.put(
  "/profile",
  authMiddleware,
  updateProfile
);

// ============================================================
// CHANGE PASSWORD
// ============================================================

router.put(
  "/change-password",
  authMiddleware,
  changePassword
);

module.exports = router;