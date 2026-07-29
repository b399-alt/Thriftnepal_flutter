const User = require('../models/User');
const generateToken = require('../utils/generateToken');

/**
 * POST /api/auth/register
 * Access:  Public
 * Body:    name, email, password, role ("buyer" | "seller", defaults to "buyer")
 * Effect:  Hashes the password (via the User model's pre-save hook) and creates the account.
 * Returns: 201 + user profile and a signed JWT. 409 if the email is already registered.
 */
async function register(req, res, next) {
  try {
    const { name, email, password, role } = req.body;
    if (!name || !email || !password) {
      return res.status(400).json({ message: 'name, email and password are required' });
    }
    const existing = await User.findOne({ email });
    if (existing) {
      return res.status(409).json({ message: 'Email already registered' });
    }
    const user = await User.create({
      name,
      email,
      password,
      role: role === 'seller' ? 'seller' : 'buyer',
    });
    res.status(201).json({
      _id: user._id,
      name: user.name,
      email: user.email,
      role: user.role,
      token: generateToken(user._id),
    });
  } catch (err) {
    next(err);
  }
}

/**
 * POST /api/auth/login
 * Access:  Public
 * Body:    email, password
 * Returns: User profile and a signed JWT. 401 if credentials are invalid.
 */
async function login(req, res, next) {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ message: 'email and password are required' });
    }
    const user = await User.findOne({ email }).select('+password');
    if (!user || !(await user.comparePassword(password))) {
      return res.status(401).json({ message: 'Invalid email or password' });
    }
    res.json({
      _id: user._id,
      name: user.name,
      email: user.email,
      role: user.role,
      token: generateToken(user._id),
    });
  } catch (err) {
    next(err);
  }
}

/**
 * GET /api/auth/me
 * Access:  Protected
 * Returns: The currently authenticated user's document (attached by the `protect` middleware).
 */
async function getMe(req, res) {
  res.json(req.user);
}

module.exports = { register, login, getMe };
