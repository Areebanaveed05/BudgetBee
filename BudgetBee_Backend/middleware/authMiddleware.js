const jwt = require("jsonwebtoken"); //a same package used to craete the token and verify the token

const authMiddleware = (req, res, next) => { // next is used to continue to the controller if the token is valid
  try {
    // Get token from Authorization header
    const authHeader = req.headers.authorization; // Authorization header is used to send the token in the request headers Flutter will eventually send something like: Authorization: Bearer eyJhbGciOiJIUzI1Ni...

    // check if token exists
    if (!authHeader) {
      return res.status(401).json({
        success: false,
        message: "No token provided",
      });
    }

    // Expected format: Bearer TOKEN
    const token = authHeader.split(" ")[1]; //get the actual token from the header by splitting the string and getting the second part

    if (!token) {
      return res.status(401).json({
        success: false,
        message: "Invalid authorization format",
      });
    }

    // Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // Store user information in request
    req.user = decoded; // save the user data in the request object

    // Continue to controller
    next();

  } catch (error) {
    return res.status(401).json({
      success: false,
      message: "Invalid or expired token",
    });
  }
};

module.exports = authMiddleware;