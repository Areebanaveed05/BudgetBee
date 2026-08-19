const express = require("express");

const router = express.Router();

const authMiddleware = require("../middleware/authMiddleware");

const {
  createGoal,
  getGoals,
  getGoalById,
  updateGoal,
  deleteGoal,
} = require("../controllers/goalController");

// Create Goal
router.post("/", authMiddleware, createGoal);

// Get All Goals
router.get("/", authMiddleware, getGoals);

// Get Single Goal
router.get("/:id", authMiddleware, getGoalById);

// Update Goal
router.put("/:id", authMiddleware, updateGoal);

// Delete Goal
router.delete("/:id", authMiddleware, deleteGoal);

module.exports = router;