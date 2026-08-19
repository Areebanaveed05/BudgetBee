const express = require("express");

const router = express.Router();

const authMiddleware = require("../middleware/authMiddleware");

const {
    getHome,
    getAbout,
    getTest
} = require("../controllers/testController");

// Public routes
router.get("/", getHome);

router.get("/about", getAbout);

// Protected route
router.get("/protected", authMiddleware, getTest);

module.exports = router;