const mongoose = require("mongoose"); //importing Mongoose because it gives us the tools to create schemas and models.

// Create User Schema
const userSchema = new mongoose.Schema( //creates the blueprint for our users.
  {
    name: {
      type: String, //It stores text.
      required: true, //Name cannot be empty.
      trim: true, //Removes extra spaces.
    },

    email: {
      type: String,
      required: true,
      unique: true, //Email must be unique for each user and This prevents duplicate accounts..
      lowercase: true,
      trim: true,
    },

    password: {
      type: String,
      required: true,
    },
  },
  {
    timestamps: true,  /*You don't need to create these fields yourself.
MongoDB automatically adds:
{
  "createdAt": "...",
  "updatedAt": "..."
}
Every time you create or update a user.*/
  }
);

// Create Model
const User = mongoose.model("User", userSchema); //Create a model named User using userSchema

// Export Model
module.exports = User;