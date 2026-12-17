// 1. Import packages
require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const app = express();
app.use(express.json());
app.use((req, res, next) => {
  if (!req.body) {
    req.body = {};
  }
  next();
});
app.use((req, res, next) => {
  const start = Date.now();
  console.log('AAYA', req.method, req.url);
  res.on('finish', () => console.log('GAYA', res.statusCode, Date.now() - start, 'ms'));
  next();
});

// 2. Database models
const userSchema = new mongoose.Schema({
  name: { type: String, required: true, trim: true },
  email: { type: String, required: true, unique: true, lowercase: true, trim: true },
  password: { type: String, required: true }
});

const taskSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  title: { type: String, required: true, trim: true },
  description: { type: String, default: '' },
  priority: { type: String, enum: ['low', 'medium', 'high'], default: 'medium' },
  dueDate: { type: Date, required: true },
  completed: { type: Boolean, default: false }
}, { timestamps: true });

const User = mongoose.model('User', userSchema);
const Task = mongoose.model('Task', taskSchema);

// 3. Helper functions
function createToken(user) {
  return jwt.sign({ id: user.id }, process.env.JWT_SECRET, { expiresIn: '7d' });
}

function isValidEmail(email) {
  return /^\S+@\S+\.\S+$/.test(email);
}

// 4. Login check
async function auth(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const token = header.replace('Bearer ', '');
    const data = jwt.verify(token, process.env.JWT_SECRET);
    const user = await User.findById(data.id);

    if (!user) {
      return res.status(401).json({ message: 'Please log in again' });
    }

    req.user = user;
    next();
  } catch (error) {
    res.status(401).json({ message: 'Please log in again' });
  }
}

// 5. Register and login
app.post('/api/register', async (req, res) => {
  const name = String(req.body.name || '').trim();
  const email = String(req.body.email || '').trim().toLowerCase();
  const password = String(req.body.password || '');

  if (!name || !isValidEmail(email) || password.length < 6) {
    return res.status(400).json({ message: 'Enter name, valid email and 6+ character password' });
  }

  const hashedPassword = await bcrypt.hash(password, 10);
  const user = await User.create({ name: name, email: email, password: hashedPassword });

  res.status(201).json({ token: createToken(user), user: { name: user.name, email: user.email } });
});

app.post('/api/login', async (req, res) => {
  const email = String(req.body.email || '').trim().toLowerCase();
  const password = String(req.body.password || '');
  console.log('1 DB query shuru');
  const user = await User.findOne({ email: email });
  console.log('2 user mila?', !!user);
  if (!user) {
    return res.status(401).json({ message: 'Wrong email or password' });
  }

  const correct = await bcrypt.compare(password, user.password);
  console.log('3 password check', correct);
  if (!correct) {
    return res.status(401).json({ message: 'Wrong email or password' });
  }

  res.json({ token: createToken(user), user: { name: user.name, email: user.email } });
});

// 6. Profile
app.get('/api/me', auth, (req, res) => {
  res.json({ name: req.user.name, email: req.user.email });
});

app.put('/api/me', auth, async (req, res) => {
  const name = String(req.body.name || '').trim();
  const email = String(req.body.email || '').trim();

  if (email && !isValidEmail(email)) {
    return res.status(400).json({ message: 'Enter a valid email' });
  }
  if (name) {
    req.user.name = name;
  }
  if (email) {
    req.user.email = email;
  }

  await req.user.save();
  res.json({ name: req.user.name, email: req.user.email });
});

app.put('/api/me/password', auth, async (req, res) => {
  const currentPassword = String(req.body.currentPassword || '');
  const newPassword = String(req.body.newPassword || '');

  const correct = await bcrypt.compare(currentPassword, req.user.password);
  if (!correct) {
    return res.status(400).json({ message: 'Current password is wrong' });
  }
  if (newPassword.length < 6) {
    return res.status(400).json({ message: 'New password needs 6+ characters' });
  }

  req.user.password = await bcrypt.hash(newPassword, 10);
  await req.user.save();
  res.json({ token: createToken(req.user) });
});

// 7. Tasks (every query checks the owner)
app.get('/api/tasks', auth, async (req, res) => {
  const filter = { user: req.user._id };
  const status = req.query.status;
  const now = new Date();

  if (status === 'pending') {
    filter.completed = false;
  }
  if (status === 'completed') {
    filter.completed = true;
  }
  if (status === 'overdue') {
    filter.completed = false;
    filter.dueDate = { $lt: now };
  }
  if (status === 'upcoming') {
    filter.completed = false;
    filter.dueDate = { $gte: now };
  }
  if (req.query.priority) {
    filter.priority = String(req.query.priority);
  }
  if (req.query.q) {
    const text = String(req.query.q).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const search = new RegExp(text, 'i');
    filter.$or = [{ title: search }, { description: search }];
  }

  const tasks = await Task.find(filter).sort({ dueDate: 1 });
  res.json(tasks);
});

app.post('/api/tasks', auth, async (req, res) => {
  const task = await Task.create({
    user: req.user._id,
    title: req.body.title,
    description: req.body.description,
    priority: req.body.priority,
    dueDate: req.body.dueDate
  });
  res.status(201).json(task);
});

app.get('/api/tasks/:id', auth, async (req, res) => {
  const task = await Task.findOne({ _id: req.params.id, user: req.user._id });
  if (!task) {
    return res.status(404).json({ message: 'Task not found' });
  }
  res.json(task);
});

app.put('/api/tasks/:id', auth, async (req, res) => {
  const task = await Task.findOne({ _id: req.params.id, user: req.user._id });
  if (!task) {
    return res.status(404).json({ message: 'Task not found' });
  }

  if (req.body.title !== undefined) task.title = req.body.title;
  if (req.body.description !== undefined) task.description = req.body.description;
  if (req.body.priority !== undefined) task.priority = req.body.priority;
  if (req.body.dueDate !== undefined) task.dueDate = req.body.dueDate;
  if (req.body.completed !== undefined) task.completed = req.body.completed;

  await task.save();
  res.json(task);
});

app.delete('/api/tasks/:id', auth, async (req, res) => {
  const task = await Task.findOneAndDelete({ _id: req.params.id, user: req.user._id });
  if (!task) {
    return res.status(404).json({ message: 'Task not found' });
  }
  res.json({ message: 'Deleted' });
});

// 8. Errors
app.use((error, req, res, next) => {
  if (error.code === 11000) {
    return res.status(409).json({ message: 'Email already registered' });
  }
  if (error.name === 'ValidationError' || error.name === 'CastError') {
    return res.status(400).json({ message: 'Invalid input' });
  }
  console.log(error);
  res.status(500).json({ message: 'Something went wrong' });
});

// 9. Start the server
async function start() {
  await mongoose.connect(process.env.MONGO_URI);
  app.listen(process.env.PORT || 5000, () => console.log('API running'));
}
start();