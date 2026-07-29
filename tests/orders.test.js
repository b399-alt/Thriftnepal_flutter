const request = require('supertest');
const createApp = require('../app');
const { registerUser, createAdmin, createItem } = require('./helpers');

const app = createApp();

async function buy(app, buyerToken, itemId) {
  return request(app).post('/api/orders').set('Authorization', `Bearer ${buyerToken}`).send({ itemId });
}

describe('POST /api/orders', () => {
  it('lets a buyer purchase an available item and marks it sold', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const item = await createItem(app, seller.token);

    const res = await buy(app, buyer.token, item._id);
    expect(res.status).toBe(201);
    expect(res.body.status).toBe('confirmed');

    const check = await request(app).get(`/api/items/${item._id}`);
    expect(check.body.status).toBe('sold');
  });

  it('requires authentication', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const item = await createItem(app, seller.token);
    const res = await request(app).post('/api/orders').send({ itemId: item._id });
    expect(res.status).toBe(401);
  });

  it('returns 400 when itemId is missing', async () => {
    const buyer = await registerUser(app, { role: 'buyer' });
    const res = await request(app).post('/api/orders').set('Authorization', `Bearer ${buyer.token}`).send({});
    expect(res.status).toBe(400);
  });

  it('returns 404 when the item does not exist', async () => {
    const buyer = await registerUser(app, { role: 'buyer' });
    const res = await buy(app, buyer.token, '64b111111111111111111111');
    expect(res.status).toBe(404);
  });

  it('returns 409 when the item is already sold', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer1 = await registerUser(app, { role: 'buyer' });
    const buyer2 = await registerUser(app, { role: 'buyer' });
    const item = await createItem(app, seller.token);

    await buy(app, buyer1.token, item._id);
    const res = await buy(app, buyer2.token, item._id);
    expect(res.status).toBe(409);
  });
});

describe('GET /api/orders/mine', () => {
  it('returns an empty array when the buyer has no orders', async () => {
    const buyer = await registerUser(app, { role: 'buyer' });
    const res = await request(app).get('/api/orders/mine').set('Authorization', `Bearer ${buyer.token}`);
    expect(res.status).toBe(200);
    expect(res.body).toEqual([]);
  });

  it("only returns the requesting buyer's own orders", async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer1 = await registerUser(app, { role: 'buyer' });
    const buyer2 = await registerUser(app, { role: 'buyer' });
    const item1 = await createItem(app, seller.token, { title: 'Item 1' });
    const item2 = await createItem(app, seller.token, { title: 'Item 2' });

    await buy(app, buyer1.token, item1._id);
    await buy(app, buyer2.token, item2._id);

    const res = await request(app).get('/api/orders/mine').set('Authorization', `Bearer ${buyer1.token}`);
    expect(res.body).toHaveLength(1);
    expect(res.body[0].item.title).toBe('Item 1');
  });

  it('requires authentication', async () => {
    const res = await request(app).get('/api/orders/mine');
    expect(res.status).toBe(401);
  });
});

describe('GET /api/orders/:id', () => {
  it('lets the buyer view their own order', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const item = await createItem(app, seller.token);
    const order = (await buy(app, buyer.token, item._id)).body;

    const res = await request(app).get(`/api/orders/${order._id}`).set('Authorization', `Bearer ${buyer.token}`);
    expect(res.status).toBe(200);
  });

  it('forbids a different user from viewing the order', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const stranger = await registerUser(app, { role: 'buyer' });
    const item = await createItem(app, seller.token);
    const order = (await buy(app, buyer.token, item._id)).body;

    const res = await request(app).get(`/api/orders/${order._id}`).set('Authorization', `Bearer ${stranger.token}`);
    expect(res.status).toBe(403);
  });

  it('lets an admin view any order', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const admin = await createAdmin(app);
    const item = await createItem(app, seller.token);
    const order = (await buy(app, buyer.token, item._id)).body;

    const res = await request(app).get(`/api/orders/${order._id}`).set('Authorization', `Bearer ${admin.token}`);
    expect(res.status).toBe(200);
  });

  it('returns 404 for a non-existent order', async () => {
    const buyer = await registerUser(app, { role: 'buyer' });
    const res = await request(app).get('/api/orders/64b111111111111111111111').set('Authorization', `Bearer ${buyer.token}`);
    expect(res.status).toBe(404);
  });

  it('requires authentication', async () => {
    const res = await request(app).get('/api/orders/64b111111111111111111111');
    expect(res.status).toBe(401);
  });
});

describe('GET /api/orders (admin only)', () => {
  it('lets an admin list every order', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const admin = await createAdmin(app);
    const item = await createItem(app, seller.token);
    await buy(app, buyer.token, item._id);

    const res = await request(app).get('/api/orders').set('Authorization', `Bearer ${admin.token}`);
    expect(res.status).toBe(200);
    expect(res.body).toHaveLength(1);
  });

  it('forbids a non-admin from listing all orders', async () => {
    const buyer = await registerUser(app, { role: 'buyer' });
    const res = await request(app).get('/api/orders').set('Authorization', `Bearer ${buyer.token}`);
    expect(res.status).toBe(403);
  });

  it('requires authentication', async () => {
    const res = await request(app).get('/api/orders');
    expect(res.status).toBe(401);
  });
});

describe('PATCH /api/orders/:id/cancel', () => {
  it('lets the buyer cancel their own order and reverts the item to available', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const item = await createItem(app, seller.token);
    const order = (await buy(app, buyer.token, item._id)).body;

    const res = await request(app).patch(`/api/orders/${order._id}/cancel`).set('Authorization', `Bearer ${buyer.token}`);
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('cancelled');

    const check = await request(app).get(`/api/items/${item._id}`);
    expect(check.body.status).toBe('available');
  });

  it('forbids a different user from cancelling the order', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const stranger = await registerUser(app, { role: 'buyer' });
    const item = await createItem(app, seller.token);
    const order = (await buy(app, buyer.token, item._id)).body;

    const res = await request(app).patch(`/api/orders/${order._id}/cancel`).set('Authorization', `Bearer ${stranger.token}`);
    expect(res.status).toBe(403);
  });

  it('lets an admin cancel any order', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const admin = await createAdmin(app);
    const item = await createItem(app, seller.token);
    const order = (await buy(app, buyer.token, item._id)).body;

    const res = await request(app).patch(`/api/orders/${order._id}/cancel`).set('Authorization', `Bearer ${admin.token}`);
    expect(res.status).toBe(200);
  });

  it('returns 404 for a non-existent order', async () => {
    const buyer = await registerUser(app, { role: 'buyer' });
    const res = await request(app).patch('/api/orders/64b111111111111111111111/cancel').set('Authorization', `Bearer ${buyer.token}`);
    expect(res.status).toBe(404);
  });

  it('returns 409 when the order is already cancelled', async () => {
    const seller = await registerUser(app, { role: 'seller' });
    const buyer = await registerUser(app, { role: 'buyer' });
    const item = await createItem(app, seller.token);
    const order = (await buy(app, buyer.token, item._id)).body;

    await request(app).patch(`/api/orders/${order._id}/cancel`).set('Authorization', `Bearer ${buyer.token}`);
    const res = await request(app).patch(`/api/orders/${order._id}/cancel`).set('Authorization', `Bearer ${buyer.token}`);
    expect(res.status).toBe(409);
  });

  it('requires authentication', async () => {
    const res = await request(app).patch('/api/orders/64b111111111111111111111/cancel');
    expect(res.status).toBe(401);
  });
});
