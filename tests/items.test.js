const request = require('supertest');
const createApp = require('../app');
const { registerUser, createAdmin, createItem } = require('./helpers');

const app = createApp();

describe('GET /api/items', () => {
  it('returns an empty array when there are no items', async () => {
    const res = await request(app).get('/api/items');
    expect(res.status).toBe(200);
    expect(res.body).toEqual([]);
  });

  it('returns all items', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    await createItem(app, token, { title: 'Item A' });
    await createItem(app, token, { title: 'Item B' });

    const res = await request(app).get('/api/items');
    expect(res.status).toBe(200);
    expect(res.body).toHaveLength(2);
  });

  it('filters items by category', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    await createItem(app, token, { title: 'Shirt', category: 'clothing' });
    await createItem(app, token, { title: 'Boots', category: 'shoes' });

    const res = await request(app).get('/api/items').query({ category: 'shoes' });
    expect(res.status).toBe(200);
    expect(res.body).toHaveLength(1);
    expect(res.body[0].title).toBe('Boots');
  });

  it('filters items by condition', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    await createItem(app, token, { title: 'New Shoes', condition: 'new' });
    await createItem(app, token, { title: 'Fair Shoes', condition: 'fair' });

    const res = await request(app).get('/api/items').query({ condition: 'new' });
    expect(res.body).toHaveLength(1);
    expect(res.body[0].title).toBe('New Shoes');
  });

  it('filters items by status', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, token, { title: 'Sellable' });
    await request(app).put(`/api/items/${item._id}`).set('Authorization', `Bearer ${token}`).send({ status: 'sold' });

    const res = await request(app).get('/api/items').query({ status: 'sold' });
    expect(res.body).toHaveLength(1);
    expect(res.body[0].title).toBe('Sellable');
  });

  it('supports free-text search via the q parameter', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    await createItem(app, token, { title: 'Vintage Denim Jacket', description: 'Classic look' });
    await createItem(app, token, { title: 'Wool Sweater', description: 'Warm winter wear' });

    const res = await request(app).get('/api/items').query({ q: 'Denim' });
    expect(res.body.length).toBeGreaterThanOrEqual(1);
    expect(res.body.some((i) => i.title === 'Vintage Denim Jacket')).toBe(true);
  });
});

describe('GET /api/items/:id', () => {
  it('returns a single item with the seller populated', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, token);

    const res = await request(app).get(`/api/items/${item._id}`);
    expect(res.status).toBe(200);
    expect(res.body.seller.name).toBeDefined();
  });

  it('returns 404 for a well-formed but non-existent id', async () => {
    const res = await request(app).get('/api/items/64b111111111111111111111');
    expect(res.status).toBe(404);
  });

  it('returns an error for a malformed id', async () => {
    const res = await request(app).get('/api/items/not-a-valid-id');
    expect(res.status).toBeGreaterThanOrEqual(400);
  });
});

describe('GET /api/items/mine', () => {
  it('requires authentication', async () => {
    const res = await request(app).get('/api/items/mine');
    expect(res.status).toBe(401);
  });

  it("returns only the requesting user's own items", async () => {
    const seller1 = await registerUser(app, { role: 'seller' });
    const seller2 = await registerUser(app, { role: 'seller' });
    await createItem(app, seller1.token, { title: 'Seller 1 item' });
    await createItem(app, seller2.token, { title: 'Seller 2 item' });

    const res = await request(app).get('/api/items/mine').set('Authorization', `Bearer ${seller1.token}`);
    expect(res.status).toBe(200);
    expect(res.body).toHaveLength(1);
    expect(res.body[0].title).toBe('Seller 1 item');
  });
});

describe('POST /api/items', () => {
  it('creates an item when authenticated', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const res = await request(app)
      .post('/api/items')
      .set('Authorization', `Bearer ${token}`)
      .send({ title: 'Bookshelf', description: 'Wooden', category: 'furniture', price: 1500 });

    expect(res.status).toBe(201);
    expect(res.body.title).toBe('Bookshelf');
  });

  it('requires authentication', async () => {
    const res = await request(app)
      .post('/api/items')
      .send({ title: 'X', description: 'Y', category: 'other', price: 10 });
    expect(res.status).toBe(401);
  });

  it.each(['title', 'description', 'category', 'price'])('rejects creation missing "%s"', async (field) => {
    const { token } = await registerUser(app, { role: 'seller' });
    const payload = { title: 'X', description: 'Y', category: 'other', price: 10 };
    delete payload[field];

    const res = await request(app).post('/api/items').set('Authorization', `Bearer ${token}`).send(payload);
    expect(res.status).toBe(400);
  });

  it('defaults condition to "good" when not supplied', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, token, { condition: undefined });
    expect(item.condition).toBe('good');
  });
});

describe('PUT /api/items/:id', () => {
  it('allows the owner to update their item', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, token);

    const res = await request(app)
      .put(`/api/items/${item._id}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ price: 999 });

    expect(res.status).toBe(200);
    expect(res.body.price).toBe(999);
  });

  it('forbids a non-owner from updating the item', async () => {
    const owner = await registerUser(app, { role: 'seller' });
    const other = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, owner.token);

    const res = await request(app)
      .put(`/api/items/${item._id}`)
      .set('Authorization', `Bearer ${other.token}`)
      .send({ price: 1 });

    expect(res.status).toBe(403);
  });

  it('allows an admin to update any item', async () => {
    const owner = await registerUser(app, { role: 'seller' });
    const admin = await createAdmin(app);
    const item = await createItem(app, owner.token);

    const res = await request(app)
      .put(`/api/items/${item._id}`)
      .set('Authorization', `Bearer ${admin.token}`)
      .send({ price: 42 });

    expect(res.status).toBe(200);
    expect(res.body.price).toBe(42);
  });

  it('returns 404 when updating a non-existent item', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const res = await request(app)
      .put('/api/items/64b111111111111111111111')
      .set('Authorization', `Bearer ${token}`)
      .send({ price: 1 });
    expect(res.status).toBe(404);
  });

  it('requires authentication', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, token);
    const res = await request(app).put(`/api/items/${item._id}`).send({ price: 1 });
    expect(res.status).toBe(401);
  });

  it('only changes the fields provided, leaving others intact', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, token, { title: 'Original Title', price: 500 });

    const res = await request(app)
      .put(`/api/items/${item._id}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ price: 600 });

    expect(res.body.title).toBe('Original Title');
    expect(res.body.price).toBe(600);
  });
});

describe('DELETE /api/items/:id', () => {
  it('allows the owner to delete their item', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, token);

    const res = await request(app).delete(`/api/items/${item._id}`).set('Authorization', `Bearer ${token}`);
    expect(res.status).toBe(200);

    const check = await request(app).get(`/api/items/${item._id}`);
    expect(check.status).toBe(404);
  });

  it('forbids a non-owner from deleting the item', async () => {
    const owner = await registerUser(app, { role: 'seller' });
    const other = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, owner.token);

    const res = await request(app).delete(`/api/items/${item._id}`).set('Authorization', `Bearer ${other.token}`);
    expect(res.status).toBe(403);
  });

  it('allows an admin to delete any item', async () => {
    const owner = await registerUser(app, { role: 'seller' });
    const admin = await createAdmin(app);
    const item = await createItem(app, owner.token);

    const res = await request(app).delete(`/api/items/${item._id}`).set('Authorization', `Bearer ${admin.token}`);
    expect(res.status).toBe(200);
  });

  it('returns 404 when deleting a non-existent item', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const res = await request(app).delete('/api/items/64b111111111111111111111').set('Authorization', `Bearer ${token}`);
    expect(res.status).toBe(404);
  });

  it('requires authentication', async () => {
    const { token } = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, token);
    const res = await request(app).delete(`/api/items/${item._id}`);
    expect(res.status).toBe(401);
  });
});
