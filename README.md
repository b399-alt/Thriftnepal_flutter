# Thrift Nepal — Backend

REST API for the Thrift Nepal second-hand store app. Node.js + Express + MongoDB (Mongoose).

Frontend lives in a separate sibling project: `../Thrift_nepal_frontend`.

## Setup

```bash
npm install
copy .env.example .env   # then edit MONGO_URI / JWT_SECRET if needed
npm run seed              # optional: adds a demo seller + 4 items
npm run dev                # starts on http://localhost:5000
```

Requires a running MongoDB instance (local `mongod` or a MongoDB Atlas connection string in `MONGO_URI`).

## API endpoints
- `POST /api/auth/register` — create account (buyer or seller)
- `POST /api/auth/login` — get JWT
- `GET /api/auth/me` — current user (protected)
- `GET /api/items` — list items, filter by `category`, `condition`, `status`, `q`
- `GET /api/items/mine` — items listed by the current user (protected)
- `GET /api/items/:id` — item detail
- `POST /api/items` — create listing (protected)
- `PUT /api/items/:id` — update own listing (protected, owner/admin)
- `DELETE /api/items/:id` — delete own listing (protected, owner/admin)
- `POST /api/orders` — buy an item, marks it sold (protected)
- `GET /api/orders` — list every order (protected, admin only)
- `GET /api/orders/mine` — buyer's order history (protected)
- `GET /api/orders/:id` — single order detail (protected, owner/admin)
- `PATCH /api/orders/:id/cancel` — cancel an order, reverts item to available (protected, owner/admin)

Every route/controller function has a JSDoc comment above it describing access level, expected body/params, and possible responses.

## Testing
Jest + Supertest against an isolated in-memory MongoDB instance (`mongodb-memory-server`) — no real database is touched.

```bash
npm test
```

68 test cases across `tests/auth.test.js`, `tests/items.test.js`, `tests/orders.test.js`, covering success paths, validation errors, ownership/role authorization (401/403), and not-found (404) cases for every endpoint.

## Demo login
After running `npm run seed`:
- Email: `seller@thriftnepal.com`
- Password: `password123`
