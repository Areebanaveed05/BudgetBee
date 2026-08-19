const express = require("express");

const router = express.Router();

const authMiddleware = require("../middleware/authMiddleware");

const {
  createIncome,
  getIncome,
  getIncomeById,
  updateIncome,
  deleteIncome,
} = require("../controllers/incomeController");

router.post("/", authMiddleware, createIncome);

router.get("/", authMiddleware, getIncome);

router.get("/:id", authMiddleware, getIncomeById);

router.put("/:id", authMiddleware, updateIncome);

router.delete("/:id", authMiddleware, deleteIncome);

module.exports = router;