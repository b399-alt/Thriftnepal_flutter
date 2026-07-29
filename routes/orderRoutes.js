const express = require('express');
const {
  createOrder,
  getMyOrders,
  getOrderById,
  getAllOrders,
  cancelOrder,
} = require('../controllers/orderController');
const { protect, authorize } = require('../middleware/auth');

const router = express.Router();

// Static routes ("mine") must be registered before the "/:id" route below.
router.post('/', protect, createOrder); // POST  /api/orders
router.get('/', protect, authorize('admin'), getAllOrders); // GET   /api/orders (admin only)
router.get('/mine', protect, getMyOrders); // GET   /api/orders/mine
router.get('/:id', protect, getOrderById); // GET   /api/orders/:id
router.patch('/:id/cancel', protect, cancelOrder); // PATCH /api/orders/:id/cancel

module.exports = router;
