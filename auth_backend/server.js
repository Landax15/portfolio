// server.js (full updated)
const express = require("express");
const mysql = require("mysql2");
const bodyParser = require("body-parser");
const cors = require("cors");
const multer = require("multer");
const path = require("path");
const fs = require("fs");

const app = express();
app.use(cors());
app.use(bodyParser.json());

// serve uploads folder
const uploadDir = path.join(__dirname, "uploads");
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir);
app.use("/uploads", express.static(uploadDir));

// MySQL connection
const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "airlink_db",
});

db.connect((err) => {
  if (err) {
    console.error("❌ MySQL Error:", err);
    return;
  }
  console.log("✅ Connected to airlink_db");
});

// multer storage
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, uploadDir);
  },
  filename: function (req, file, cb) {
    const ext = path.extname(file.originalname);
    const fname = `${Date.now()}-${Math.round(Math.random()*1000)}${ext}`;
    cb(null, fname);
  },
});
const upload = multer({ storage });

// SIGNUP
app.post("/signup", (req, res) => {
  const {
    name,
    email,
    password,
    birthdate = null,
    gender = null,
    phone = null,
    profession = null,
    city = null,
    interests = null,
  } = req.body;

  const sql = `
    INSERT INTO users 
    (name, email, password, birthdate, gender, phone, profession, city, interests)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
  `;

  db.query(
    sql,
    [name, email, password, birthdate, gender, phone, profession, city, interests],
    (err) => {
      if (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: "Signup failed" });
      }
      res.json({ success: true, message: "Account created successfully" });
    }
  );
});

// LOGIN
app.post("/login", (req, res) => {
  const { email, password } = req.body;

  db.query(
    "SELECT * FROM users WHERE email = ? AND password = ?",
    [email, password],
    (err, results) => {
      if (err) return res.status(500).json({ success: false, message: "Server error" });

      if (results.length > 0) {
        res.json({ success: true, user: results[0] });
      } else {
        res.status(401).json({ success: false, message: "Invalid email or password" });
      }
    }
  );
});

// GET USER
app.post("/getUser", (req, res) => {
  const { email } = req.body;

  db.query("SELECT * FROM users WHERE email = ?", [email], (err, results) => {
    if (err) return res.status(500).json({ success: false, message: "Server error" });
    if (results.length === 0) return res.status(404).json({ success: false, message: "User not found" });

    // return row; ensure we return birthdate column name (same as we use in frontend)
    res.json({ success: true, user: results[0] });
  });
});

// UPDATE USER
app.post("/updateUser", (req, res) => {
  const {
    email,
    birthdate = null,
    gender = null,
    phone = null,
    profession = null,
    city = null,
    interests = null,
  } = req.body;

  const sql = `
    UPDATE users 
    SET birthdate=?, gender=?, phone=?, profession=?, city=?, interests=?
    WHERE email=?
  `;

  db.query(
    sql,
    [birthdate, gender, phone, profession, city, interests, email],
    (err) => {
      if (err) {
        console.error("❌ Update error:", err);
        return res.status(500).json({ success: false, message: "Update failed" });
      }
      res.json({ success: true, message: "Profile updated successfully" });
    }
  );
});

// UPLOAD AVATAR (multipart) — expects 'avatar' file and 'email' field
app.post("/uploadAvatar", upload.single("avatar"), (req, res) => {
  try {
    const file = req.file;
    const email = req.body.email;
    if (!file || !email) {
      return res.status(400).json({ success: false, message: "Missing file or email" });
    }

    const relPath = `uploads/${file.filename}`; // relative to server root
    // update DB
    db.query("UPDATE users SET avatar = ? WHERE email = ?", [relPath, email], (err) => {
      if (err) {
        console.error("DB update avatar error:", err);
        return res.status(500).json({ success: false, message: "DB update failed" });
      }
      res.json({ success: true, path: relPath, message: "Avatar uploaded" });
    });
  } catch (e) {
    console.error("Upload error:", e);
    res.status(500).json({ success: false, message: "Upload failed" });
  }
});

// start server
app.listen(3000, () => {
  console.log("🚀 Server running on http://localhost:3000");
});
