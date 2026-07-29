const request = require('supertest');
const createApp = require('../app');
const { uniqueEmail } = require('./helpers');

const app = createApp();

describe('POST /api/auth/register', () => {
  it('registers a new buyer and returns a token', async () => {
    const res = await request(app)
      .post('/api/auth/register')
      .send({ name: 'Alice', email: uniqueEmail('alice'), password: 'password123' });

    expect(res.status).toBe(201);
    expect(res.body.token).toBeDefined();
    expect(res.body.role).toBe('buyer');
  });

  it('registers a seller when role is explicitly "seller"', async () => {
    const res = await request(app)
      .post('/api/auth/register')
      .send({ name: 'Bob', email: uniqueEmail('bob'), password: 'password123', role: 'seller' });

    expect(res.status).toBe(201);
    expect(res.body.role).toBe('seller');
  });

  it.each(['name', 'email', 'password'])('rejects registration missing "%s"', async (field) => {
    const payload = { name: 'C', email: uniqueEmail('missing'), password: 'password123' };
    delete payload[field];

    const res = await request(app).post('/api/auth/register').send(payload);
    expect(res.status).toBe(400);
  });

  it('rejects a duplicate email with 409', async () => {
    const email = uniqueEmail('dup');
    await request(app).post('/api/auth/register').send({ name: 'D', email, password: 'password123' });

    const res = await request(app).post('/api/auth/register').send({ name: 'D2', email, password: 'password123' });
    expect(res.status).toBe(409);
  });

  it('never returns the password in the response body', async () => {
    const res = await request(app)
      .post('/api/auth/register')
      .send({ name: 'E', email: uniqueEmail('e'), password: 'password123' });

    expect(res.body.password).toBeUndefined();
  });

  it('stores the password hashed, not in plaintext', async () => {
    const email = uniqueEmail('hash');
    await request(app).post('/api/auth/register').send({ name: 'F', email, password: 'password123' });

    const User = require('../models/User');
    const stored = await User.findOne({ email }).select('+password');
    expect(stored.password).not.toBe('password123');
  });
});

describe('POST /api/auth/login', () => {
  const email = uniqueEmail('login');

  beforeAll(async () => {
    const request2 = require('supertest');
    await request2(app).post('/api/auth/register').send({ name: 'Login User', email, password: 'password123' });
  });

  it('logs in with correct credentials', async () => {
    const res = await request(app).post('/api/auth/login').send({ email, password: 'password123' });
    expect(res.status).toBe(200);
    expect(res.body.token).toBeDefined();
  });

  it('rejects an incorrect password with 401', async () => {
    const res = await request(app).post('/api/auth/login').send({ email, password: 'wrongpass' });
    expect(res.status).toBe(401);
  });

  it('rejects a non-existent email with 401', async () => {
    const res = await request(app).post('/api/auth/login').send({ email: uniqueEmail('nobody'), password: 'password123' });
    expect(res.status).toBe(401);
  });

  it('rejects a login request missing the email field', async () => {
    const res = await request(app).post('/api/auth/login').send({ password: 'password123' });
    expect(res.status).toBe(400);
  });

  it('rejects a login request missing the password field', async () => {
    const res = await request(app).post('/api/auth/login').send({ email });
    expect(res.status).toBe(400);
  });
});

describe('GET /api/auth/me', () => {
  it('returns the current user when a valid token is supplied', async () => {
    const email = uniqueEmail('me');
    const register = await request(app).post('/api/auth/register').send({ name: 'Me User', email, password: 'password123' });

    const res = await request(app).get('/api/auth/me').set('Authorization', `Bearer ${register.body.token}`);
    expect(res.status).toBe(200);
    expect(res.body.email).toBe(email);
  });

  it('rejects a request with no Authorization header', async () => {
    const res = await request(app).get('/api/auth/me');
    expect(res.status).toBe(401);
  });

  it('rejects a request with a malformed token', async () => {
    const res = await request(app).get('/api/auth/me').set('Authorization', 'Bearer not.a.valid.token');
    expect(res.status).toBe(401);
  });

  it('rejects a request missing the "Bearer " prefix', async () => {
    const register = await request(app).post('/api/auth/register').send({ name: 'X', email: uniqueEmail('noprefix'), password: 'password123' });
    const res = await request(app).get('/api/auth/me').set('Authorization', register.body.token);
    expect(res.status).toBe(401);
  });
});
