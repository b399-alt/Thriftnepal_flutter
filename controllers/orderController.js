const Order = require('../models/Order');
const Item = require('../models/Item');

/**
 * POST /api/orders
 * Access:  Protected (any authenticated user, as the buyer)
 * Body:    itemId
 * Effect:  Creates a confirmed order at the item's current price and marks the item "sold".
 * Returns: 201 + the created order. 404 if the item does not exist, 409 if already sold.
 */
async function createOrder(req, res, next) {
  try {
    const { itemId } = req.body;
    if (!itemId) return res.status(400).json({ message: 'itemId is required' });

    const item = await Item.findById(itemId);
    if (!item) return res.status(404).json({ message: 'Item not found' });
    if (item.status === 'sold') return res.status(409).json({ message: 'Item already sold' });

    const order = await Order.create({
      buyer: req.user._id,
      item: item._id,
      priceAtPurchase: item.price,
      status: 'confirmed',
    });

    item.status = 'sold';
    await item.save();

    res.status(201).json(order);
  } catch (err) {
    next(err);
  }
}

/**
 * GET /api/orders/mine
 * Access:  Protected (any authenticated user)
 * Returns: The requesting user's own orders (as buyer), most recent first, with item details populated.
 */
async function getMyOrders(req, res, next) {
  try {
    const orders = await Order.find({ buyer: req.user._id })
      .populate('item')
      .sort({ createdAt: -1 });
    res.json(orders);
  } catch (err) {
    next(err);
  }
}

/**
 * GET /api/orders/:id
 * Access:  Protected — the order's own buyer, or an admin
 * Returns: A single order with item details populated. 403 if the caller is not the buyer/admin, 404 if missing.
 */
async function getOrderById(req, res, next) {
  try {
    const order = await Order.findById(req.params.id).populate('item');
    if (!order) return res.status(404).json({ message: 'Order not found' });
    if (order.buyer.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ message: 'Not allowed to view this order' });
    }
    res.json(order);
  } catch (err) {
    next(err);
  }
}

/**
 * GET /api/orders
 * Access:  Protected, admin only
 * Returns: Every order in the system, most recent first, with buyer and item populated.
 * Used for an admin order-management dashboard.
 */
async function getAllOrders(req, res, next) {
  try {
    const orders = await Order.find()
      .populate('item')
      .populate('buyer', 'name email')
      .sort({ createdAt: -1 });
    res.json(orders);
  } catch (err) {
    next(err);
  }
}

/**
 * PATCH /api/orders/:id/cancel
 * Access:  Protected — the order's own buyer, or an admin
 * Effect:  Marks the order "cancelled" and reverts the linked item back to "available".
 * Returns: The updated order. 403 if the caller is not the buyer/admin, 404 if missing,
 *          409 if the order is already cancelled.
 */
async function cancelOrder(req, res, next) {
  try {
    const order = await Order.findById(req.params.id);
    if (!order) return res.status(404).json({ message: 'Order not found' });
    if (order.buyer.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ message: 'Not allowed to cancel this order' });
    }
    if (order.status === 'cancelled') {
      return res.status(409).json({ message: 'Order is already cancelled' });
    }

    order.status = 'cancelled';
    await order.save();

    await Item.findByIdAndUpdate(order.item, { status: 'available' });

    res.json(order);
  } catch (err) {
    next(err);
  }
}

module.exports = { createOrder, getMyOrders, getOrderById, getAllOrders, cancelOrder };
