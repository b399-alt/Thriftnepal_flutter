const request = require('supertest');

let uniqueCounter = 0;
function uniqueEmail(prefix) {
  uniqueCounter += 1;
  return `${prefix}${uniqueCounter}@test.com`;
}

/**
 * Registers a new user through the real /api/auth/register endpoint and
 * returns { user, token } so tests exercise the same code path as production.
 */
async function registerUser(app, { role = 'buyer', name = 'Test User' } = {}) {
  const email = uniqueEmail(role);
  const res = await request(app)
    .post('/api/auth/register')
    .send({ name, email, password: 'password123', role });
  return { user: res.body, token: res.body.token };
}

async function createAdmin(app) {
  const { user, token } = await registerUser(app, { role: 'buyer', name: 'Admin User' });
  const User = require('../models/User');
  await User.findByIdAndUpdate(user._id, { role: 'admin' });
  return { user: { ...user, role: 'admin' }, token };
}

async function createItem(app, sellerToken, overrides = {}) {
  const res = await request(app)
    .post('/api/items')
    .set('Authorization', `Bearer ${sellerToken}`)
    .send({
      title: 'Denim Jacket',
      description: 'Barely worn blue jacket',
      category: 'clothing',
      price: 800,
      ...overrides,
    });
  return res.body;
}

module.exports = { registerUser, createAdmin, createItem, uniqueEmail };
