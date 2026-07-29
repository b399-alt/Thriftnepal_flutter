const express = require('express');
const {
  getItems,
  getMyItems,
  getItem,
  createItem,
  updateItem,
  deleteItem,
} = require('../controllers/itemController');
const { protect } = require('../middleware/auth');

const router = express.Router();

// Static "mine" route must be registered before the "/:id" route below,
// otherwise Express would treat "mine" as an :id value.
router.get('/', getItems); // GET  /api/items
router.get('/mine', protect, getMyItems); // GET  /api/items/mine
router.get('/:id', getItem); // GET  /api/items/:id
router.post('/', protect, createItem); // POST /api/items
router.put('/:id', protect, updateItem); // PUT  /api/items/:id
router.delete('/:id', protect, deleteItem); // DEL  /api/items/:id

module.exports = router;
