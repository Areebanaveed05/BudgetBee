require("dotenv").config();

console.log(process.env.MONGO_URI);

const dns = require("dns");

dns.setServers([
  "8.8.8.8",
  "1.1.1.1"
]);

const express = require("express");
const connectDB = require("./config/db"); //imports the connectDB() function from db.js. t connect to mongoDB using the connection string stored in .env file.


const testRoutes = require("./routes/testRoutes");
const authRoutes = require("./routes/authRoutes");
const expenseRoutes = require("./routes/expenseRoutes");
const incomeRoutes = require("./routes/incomeRoutes");
const dashboardRoutes = require("./routes/dashboardRoutes");
const goalRoutes = require("./routes/goalRoutes");


const app = express();

const PORT = process.env.PORT;

// Connect Database
connectDB();

// Middleware
app.use(express.json());

// Routes
app.use("/api/test", testRoutes);
app.use("/api/auth", authRoutes);
app.use("/api/expenses", expenseRoutes);
app.use("/api/income", incomeRoutes);
app.use("/api/dashboard", dashboardRoutes);
app.use("/api/goals", goalRoutes);


// Start Server
app.listen(5000, "0.0.0.0", () => {
  console.log("🚀 Server is running on http://localhost:5000");
});



