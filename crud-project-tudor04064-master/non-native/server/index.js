const express = require("express");
const cors = require("cors");
const sqlite3 = require("sqlite3").verbose();
const path = require("path");

const app = express();
app.use(cors());
app.use(express.json());

function logReq(req) {
  console.log(`➡️  ${req.method} ${req.originalUrl}`, req.body ?? "");
}

// --- SQLite DB (server-side file) ---
const dbPath = path.join(__dirname, "server.db");
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) console.error("❌ DB open error:", err.message);
  else console.log("✅ Server DB opened:", dbPath);
});

// Create tables if not exist
db.serialize(() => {
  db.run(`
    CREATE TABLE IF NOT EXISTS exercises (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      muscleGroup TEXT NOT NULL,
      equipment TEXT NOT NULL,
      measurementUnit TEXT NOT NULL,
      notes TEXT,
      isFavorite INTEGER NOT NULL DEFAULT 0
    )
  `);

  db.run(`
    CREATE TABLE IF NOT EXISTS workouts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      date TEXT NOT NULL,
      location TEXT NOT NULL,
      exertion INTEGER NOT NULL,
      status TEXT NOT NULL,
      notes TEXT
    )
  `);

  console.log("✅ Tables ensured: exercises, workouts");
});

// ---- Health check ----
app.get("/health", (_, res) => res.json({ ok: true }));

// ======================= EXERCISES =======================

// READ all
app.get("/exercises", (req, res) => {
  logReq(req);
  db.all("SELECT * FROM exercises ORDER BY id DESC", [], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// READ by id
app.get("/exercises/:id", (req, res) => {
  logReq(req);
  db.get("SELECT * FROM exercises WHERE id = ?", [req.params.id], (err, row) => {
    if (err) return res.status(500).json({ error: err.message });
    if (!row) return res.status(404).json({ error: "Not found" });
    res.json(row);
  });
});

// CREATE (server manages id)
app.post("/exercises", (req, res) => {
  logReq(req);

  const { name, muscleGroup, equipment, measurementUnit, notes, isFavorite } = req.body;

  if (!name || !muscleGroup || !equipment || !measurementUnit) {
    return res.status(400).json({ error: "Missing required fields" });
  }

  const fav = isFavorite ? 1 : 0;

  db.run(
    `INSERT INTO exercises (name, muscleGroup, equipment, measurementUnit, notes, isFavorite)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [name, muscleGroup, equipment, measurementUnit, notes ?? null, fav],
    function (err) {
      if (err) return res.status(500).json({ error: err.message });

      res.status(201).json({
        id: this.lastID,
        name,
        muscleGroup,
        equipment,
        measurementUnit,
        notes: notes ?? null,
        isFavorite: fav,
      });
    }
  );
});

// UPDATE (id stays the same)
app.put("/exercises/:id", (req, res) => {
  logReq(req);

  const { name, muscleGroup, equipment, measurementUnit, notes, isFavorite } = req.body;

  if (!name || !muscleGroup || !equipment || !measurementUnit) {
    return res.status(400).json({ error: "Missing required fields" });
  }

  const fav = isFavorite ? 1 : 0;

  db.run(
    `UPDATE exercises
     SET name=?, muscleGroup=?, equipment=?, measurementUnit=?, notes=?, isFavorite=?
     WHERE id=?`,
    [name, muscleGroup, equipment, measurementUnit, notes ?? null, fav, req.params.id],
    function (err) {
      if (err) return res.status(500).json({ error: err.message });
      if (this.changes === 0) return res.status(404).json({ error: "Not found" });

      res.json({
        id: Number(req.params.id),
        name,
        muscleGroup,
        equipment,
        measurementUnit,
        notes: notes ?? null,
        isFavorite: fav,
      });
    }
  );
});

// DELETE (send only id)
app.delete("/exercises/:id", (req, res) => {
  logReq(req);

  db.run("DELETE FROM exercises WHERE id = ?", [req.params.id], function (err) {
    if (err) return res.status(500).json({ error: err.message });
    if (this.changes === 0) return res.status(404).json({ error: "Not found" });

    res.json({ deleted: true, id: Number(req.params.id) });
  });
});

// ======================= WORKOUTS =======================

// READ all
app.get("/workouts", (req, res) => {
  logReq(req);
  db.all("SELECT * FROM workouts ORDER BY id DESC", [], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// READ by id
app.get("/workouts/:id", (req, res) => {
  logReq(req);
  db.get("SELECT * FROM workouts WHERE id = ?", [req.params.id], (err, row) => {
    if (err) return res.status(500).json({ error: err.message });
    if (!row) return res.status(404).json({ error: "Not found" });
    res.json(row);
  });
});

// CREATE
app.post("/workouts", (req, res) => {
  logReq(req);

  const { title, date, location, exertion, status, notes } = req.body;

  if (!title || !date || !location || exertion == null || !status) {
    return res.status(400).json({ error: "Missing required fields" });
  }

  db.run(
    `INSERT INTO workouts (title, date, location, exertion, status, notes)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [title, date, location, exertion, status, notes ?? null],
    function (err) {
      if (err) return res.status(500).json({ error: err.message });

      res.status(201).json({
        id: this.lastID,
        title,
        date,
        location,
        exertion,
        status,
        notes: notes ?? null,
      });
    }
  );
});

// UPDATE
app.put("/workouts/:id", (req, res) => {
  logReq(req);

  const { title, date, location, exertion, status, notes } = req.body;

  if (!title || !date || !location || exertion == null || !status) {
    return res.status(400).json({ error: "Missing required fields" });
  }

  db.run(
    `UPDATE workouts
     SET title=?, date=?, location=?, exertion=?, status=?, notes=?
     WHERE id=?`,
    [title, date, location, exertion, status, notes ?? null, req.params.id],
    function (err) {
      if (err) return res.status(500).json({ error: err.message });
      if (this.changes === 0) return res.status(404).json({ error: "Not found" });

      res.json({
        id: Number(req.params.id),
        title,
        date,
        location,
        exertion,
        status,
        notes: notes ?? null,
      });
    }
  );
});

// DELETE
app.delete("/workouts/:id", (req, res) => {
  logReq(req);

  db.run("DELETE FROM workouts WHERE id = ?", [req.params.id], function (err) {
    if (err) return res.status(500).json({ error: err.message });
    if (this.changes === 0) return res.status(404).json({ error: "Not found" });

    res.json({ deleted: true, id: Number(req.params.id) });
  });
});

const PORT = 3000;
app.listen(PORT, () => console.log(`🚀 Server running on http://localhost:${PORT}`));
