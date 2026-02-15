
const express = require("express");
const http = require("http");
const { Server } = require("socket.io");
const { Low } = require("lowdb");
const { JSONFile } = require("lowdb/node");
const { v4: uuidv4 } = require("uuid");

const app = express();
const server = http.createServer(app);
const io = new Server(server);

app.use(express.json());
app.use(express.static("public"));

const adapter = new JSONFile("db.json");
const db = new Low(adapter);

async function initDB() {
  await db.read();
  db.data ||= { users: [] };
  await db.write();
}
initDB();

let onlineUsers = {};

app.post("/register", async (req, res) => {
  const { username, password } = req.body;
  await db.read();
  if (db.data.users.find(u => u.username === username))
    return res.status(400).json({ error: "User exists" });

  const newUser = {
    id: uuidv4(),
    username,
    password,
    rank: "Player",
    xp: 0
  };

  db.data.users.push(newUser);
  await db.write();
  res.json({ success: true });
});

app.post("/login", async (req, res) => {
  const { username, password } = req.body;
  await db.read();
  const user = db.data.users.find(u => u.username === username && u.password === password);
  if (!user) return res.status(401).json({ error: "Invalid login" });
  res.json(user);
});

io.on("connection", (socket) => {

  socket.on("join", (user) => {
    onlineUsers[socket.id] = user;
    io.emit("updateUsers", Object.values(onlineUsers));
    io.emit("message", { user: "System", text: user.username + " joined the server 🔥" });
  });

  socket.on("chatMessage", async (msg) => {
    const user = onlineUsers[socket.id];
    if (!user) return;

    await db.read();
    const dbUser = db.data.users.find(u => u.username === user.username);
    if (dbUser) {
      dbUser.xp += 5;
      await db.write();
    }

    io.emit("message", {
      user: user.username,
      rank: user.rank,
      text: msg
    });
  });

  socket.on("disconnect", () => {
    delete onlineUsers[socket.id];
    io.emit("updateUsers", Object.values(onlineUsers));
  });

});

server.listen(3000, () => {
  console.log("Server running on http://localhost:3000");
});
