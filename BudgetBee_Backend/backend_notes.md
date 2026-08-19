Package.json
/*What is package.json?
Think of it as your project's CNIC (Identity Card).
Every Node.js project has one.
It contains information*/

what is Express
Express is a framework which makes a server development easy. 
Without Express:

// 100+ lines of code

With Express:

app.get("/", (req, res) => {
   res.send("Hello");
});

Sirf kuch lines. Isi liye duniya ke zyadatar Node.js projects Express use karte hain.

API is a set of URLs (endpoints) that allow one application to communicate with another.

................................

npm install mongoose dotenv cors bcryptjs jsonwebtoken
What are these packages?
1️⃣ mongoose

This is the bridge between Node.js and MongoDB.

Without it:

Node.js

❌ Doesn't know how to talk to MongoDB

With Mongoose:

Node.js

↓

Mongoose

↓

MongoDB

Think of Mongoose as a translator.

2️⃣ dotenv

We'll have a file called:

.env

Inside it we'll store things like:

PORT=5000
MONGO_URI=your_database_url
JWT_SECRET=your_secret_key

Instead of writing passwords and database URLs directly in code.

This is much more secure.

3️⃣ cors

Remember our architecture?

Flutter

↓

Backend

Flutter and Node.js are two separate applications.

cors gives permission for them to communicate.

Think of it as a security gate.

4️⃣ bcryptjs

Suppose the user signs up with:

Password

123456

Should we save this directly in the database?

❌ Never.

Instead we convert it into something like:

$2a$10$9nks8JDJ38...

This is called hashing.

Even if someone steals the database, they won't see users' real passwords.

5️⃣ jsonwebtoken (JWT)

After login, how does the server remember the user?

By creating a token.

Example:

eyJhbGciOiJIUzI1NiIsInR5cCI...

Flutter saves this token.

On future requests, Flutter sends it back.

The server checks it and knows:

"Yes, this is Areeba."

This is how apps keep users logged in.

..........................................

What is dotenv?

Think of .env as a notebook.

.env

↓

PORT=5000

↓

MONGO_URI=...

↓

JWT_SECRET=...

Node.js cannot read this notebook by itself.

dotenv is the librarian.

It opens the notebook and loads those values into your application.


MongoDB stores Documents not tables 
e.g. 
{
   "name":"Areeba",
   "email":"areeba@gmail.com"
}

MongoDB

↓

Database

↓

Collections

↓

Documents


Level 1 — MongoDB

Think of MongoDB as a big building.

MongoDB Server

Inside that building, we can create many databases.

Level 2 — Database

Our database will be called:

BudgetBee

So:

MongoDB

↓

BudgetBee Database
Level 3 — Collections

Collections are like folders.

BudgetBee database will contain:

Users

Expenses

Income

Goals

These are called Collections.

Think of them as drawers in a filing cabinet.

Level 4 — Documents

Inside the Users collection, we'll have documents.

Example:

{
  "_id":"...",
  "name":"Areeba",
  "email":"areeba@gmail.com"
}

Another user:

{
  "_id":"...",
  "name":"Ali",
  "email":"ali@gmail.com"
}

Each JSON object is called a Document.

Before storing data, we define its structure.
That structure is called a Schema.
A Schema is simply a blueprint.
Think of a house.
Before building the house, the engineer makes a blueprint.
house:
Bedroom
Kitchen
Bathroom
Drawing Room
Similarly, before saving a user:
User:
Name
Email
Password
CreatedAt
This is our blueprint.

A Model is a JavaScript object created from a Schema.
Think like this:

Schema
   │
   ▼
Model
   │
   ▼
Database Collection

Schema defines the structure.
Model allows us to:
Save data
Update data
Delete data
Search data



Flow of working of routes controllers and model
Route = Direction 📍
It only tells where to go.
Example:
router.post("/register", registerUser);
Read it as:
"/register request? Go to registerUser."

Controller = Brain 🧠
It decides:
What to do
What to save
What to return

Model = Database Manager 💾
It knows:
How to save data
How to update data
How to delete data
How to find data

Final Architecture (The one you'll use in every Node.js project)
Flutter App
      │
      │ HTTP Request
      ▼
┌──────────────┐
│    Routes    │
│ (Reception)  │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ Controllers  │
│   (Brain)    │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│    Models    │
│ (Talk to DB) │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  MongoDB     │
└──────────────┘

bycrypt using for passwords in database
Password
    │
    ▼
Hash Function (bcrypt)
    │
    ▼
Random Hash

Encryption vs Hashing
Many beginners think these are the same.
They are not.

Encryption
Original
    │
Encrypt
    ▼
Encrypted Text
    │
Decrypt
    ▼
Original
You can get the original back.

Hashing
Original
    │
Hash
    ▼
Hash Value
You cannot convert the hash back to the original password.
That's why passwords are hashed, not encrypted.

Suppose the database stores:
$2b$10$5JQ7nM8....
The user logs in with:
BudgetBee0816
bcrypt does not decrypt the hash.
Instead it hashes the entered password again and compares it securely.
User Password
      │
      ▼
Hash Again
      │
      ▼
Compare with Stored Hash
If they match:
Login Successful ✅



JWT means JSON web token
After successful login:
Email + Password
       ↓
   Login check
       ↓
      ✅
       ↓
Generate JWT
       ↓
Send token to Flutter
The token acts like a temporary identity card for the user
Then Flutter sends that token with future requests:
Flutter
   ↓
POST /api/expenses
   +
JWT Token
   ↓
Backend

Backend checks:
Is this token valid?
      ↓
   YES → identify user → continue
   NO  → reject request

   Authentication vs Authorization
This is important.
Authentication
"Who are you?"
Login answers this.
Email + Password
       ↓
Are you Areeba?
Authorization
"Are you allowed to do this?"
JWT helps the backend recognize the authenticated user and enforce access to protected resources.
Example:
Areeba
 ↓
JWT
 ↓
Her expenses
Another user shouldn't be able to access Areeba's protected data.


Authentication Middleware
We'll create:
middleware/
    authMiddleware.js
Its job will be:
Request
   ↓
JWT Token?
   ↓
Verify Token
   ↓
Valid?
 ↙       ↘
YES       NO
 ↓         ↓
Allow     401
 ↓
Controller

For example, eventually:

POST /api/expenses
       ↓
authMiddleware
       ↓
JWT valid?
       ↓
YES
       ↓
expenseController

What is Middleware?
Middleware is a function that sits between the request and the controller.

Without middleware:
Request
   ↓
Controller
With authentication:
Request
   ↓
Authentication Middleware
   ↓
Controller

The middleware asks:
"Is this user authenticated?"