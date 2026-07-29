const Item = require('../models/Item');

/**
 * GET /api/items
 * Access:  Public
 * Query:   category, condition, status, q (free-text search on title/description)
 * Returns: Array of items, most recently created first, with seller name/email populated.
 */
async function getItems(req, res, next) {
  try {
    const { category, condition, q, status } = req.query;
    const filter = {};
    if (category) filter.category = category;
    if (condition) filter.condition = condition;
    if (status) filter.status = status;
    if (q) filter.$text = { $search: q };

    const items = await Item.find(filter).populate('seller', 'name email').sort({ createdAt: -1 });
    res.json(items);
  } catch (err) {
    next(err);
  }
}

/**
 * GET /api/items/mine
 * Access:  Protected (any authenticated user)
 * Returns: Every item listed by the requesting user, regardless of status.
 * Used by the seller "My Listings" dashboard on the frontend.
 */
async function getMyItems(req, res, next) {
  try {
    const items = await Item.find({ seller: req.user._id }).sort({ createdAt: -1 });
    res.json(items);
  } catch (err) {
    next(err);
  }
}

/**
 * GET /api/items/:id
 * Access:  Public
 * Returns: A single item with seller name/email populated, or 404 if it does not exist.
 */
async function getItem(req, res, next) {
  try {
    const item = await Item.findById(req.params.id).populate('seller', 'name email');
    if (!item) return res.status(404).json({ message: 'Item not found' });
    res.json(item);
  } catch (err) {
    next(err);
  }
}

/**
 * POST /api/items
 * Access:  Protected (any authenticated user becomes the seller)
 * Body:    title, description, category, condition, size, price, imageUrl
 * Returns: 201 + the created item. 400 if required fields are missing.
 */
async function createItem(req, res, next) {
  try {
    const { title, description, category, condition, size, price, imageUrl } = req.body;
    if (!title || !description || !category || !price) {
      return res.status(400).json({ message: 'title, description, category and price are required' });
    }
    const item = await Item.create({
      title,
      description,
      category,
      condition,
      size,
      price,
      imageUrl,
      seller: req.user._id,
    });
    res.status(201).json(item);
  } catch (err) {
    next(err);
  }
}

/**
 * PUT /api/items/:id
 * Access:  Protected — the item's own seller, or an admin
 * Body:    any subset of title, description, category, condition, size, price, imageUrl, status
 * Returns: The updated item. 403 if the caller does not own the item. 404 if it does not exist.
 */
async function updateItem(req, res, next) {
  try {
    const item = await Item.findById(req.params.id);
    if (!item) return res.status(404).json({ message: 'Item not found' });
    if (item.seller.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ message: 'Not allowed to edit this item' });
    }
    const fields = ['title', 'description', 'category', 'condition', 'size', 'price', 'imageUrl', 'status'];
    fields.forEach((field) => {
      if (req.body[field] !== undefined) item[field] = req.body[field];
    });
    await item.save();
    res.json(item);
  } catch (err) {
    next(err);
  }
}

/**
 * DELETE /api/items/:id
 * Access:  Protected — the item's own seller, or an admin
 * Returns: Confirmation message. 403 if the caller does not own the item. 404 if it does not exist.
 */
async function deleteItem(req, res, next) {
  try {
    const item = await Item.findById(req.params.id);
    if (!item) return res.status(404).json({ message: 'Item not found' });
    if (item.seller.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ message: 'Not allowed to delete this item' });
    }
    await item.deleteOne();
    res.json({ message: 'Item deleted' });
  } catch (err) {
    next(err);
  }
}

module.exports = { getItems, getMyItems, getItem, createItem, updateItem, deleteItem };
