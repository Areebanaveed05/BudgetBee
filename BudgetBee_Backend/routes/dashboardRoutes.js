const express = require("express");

const router = express.Router();

const authMiddleware = require("../middleware/authMiddleware");

const {
  getDashboardSummary,
  getExpenseStats,
} = require("../controllers/dashboardController");

router.get("/summary", authMiddleware, getDashboardSummary);
router.get("/expenses/stats", authMiddleware, getExpenseStats);

module.exports = router;