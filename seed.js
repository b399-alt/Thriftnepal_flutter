require('dotenv').config();
const connectDB = require('./config/db');
const User = require('./models/User');
const Item = require('./models/Item');

function img(id) {
  return `https://images.unsplash.com/photo-${id}?w=800&q=80&auto=format&fit=crop`;
}

const sampleItems = [
  // clothing
  { title: 'Denim Jacket', description: 'Classic blue denim jacket, barely worn.', category: 'clothing', condition: 'like-new', size: 'M', price: 800, imageUrl: img('1611312449408-fcece27cdbb7') },
  { title: 'Wool Sweater', description: 'Warm wool sweater for winter.', category: 'clothing', condition: 'fair', size: 'L', price: 500, imageUrl: img('1574201635302-388dd92a4c3f') },
  { title: 'Flannel Shirt', description: 'Soft checked flannel shirt, everyday wear.', category: 'clothing', condition: 'good', size: 'M', price: 650, imageUrl: img('1698857494817-d244cb4231a8') },
  { title: 'Leather Jacket', description: 'Genuine leather biker jacket, statement piece.', category: 'clothing', condition: 'like-new', size: 'L', price: 3200, imageUrl: img('1551028719-00167b16eac5') },

  // shoes
  { title: 'Leather Boots', description: 'Brown leather boots, good grip.', category: 'shoes', condition: 'good', size: '9', price: 1200, imageUrl: img('1605733160314-4fc7dac4bb16') },
  { title: 'White Sneakers', description: 'Clean white sneakers, lightly used.', category: 'shoes', condition: 'like-new', size: '8', price: 1000, imageUrl: img('1542291026-7eec264c27ff') },
  { title: 'Running Shoes', description: 'Cushioned running shoes, great for daily jogs.', category: 'shoes', condition: 'good', size: '9', price: 1500, imageUrl: img('1606107557195-0e29a4b5b4aa') },

  // accessories
  { title: 'Leather Handbag', description: 'Genuine leather handbag, minor wear on the strap.', category: 'accessories', condition: 'good', size: 'N/A', price: 1800, imageUrl: img('1605733513597-a8f8341084e6') },
  { title: 'Wrist Watch', description: 'Analog wrist watch with leather strap.', category: 'accessories', condition: 'good', size: 'N/A', price: 2200, imageUrl: img('1523170335258-f5ed11844a49') },
  { title: 'Sunglasses', description: 'UV-protected sunglasses, barely scratched.', category: 'accessories', condition: 'like-new', size: 'N/A', price: 600, imageUrl: img('1511499767150-a48a237f0083') },

  // electronics
  { title: 'Wireless Headphones', description: 'Over-ear wireless headphones, battery still holds well.', category: 'electronics', condition: 'good', size: 'N/A', price: 2500, imageUrl: img('1505740420928-5e560c06d30e') },
  { title: 'Vintage Camera', description: 'Retro film camera, fully functional.', category: 'electronics', condition: 'fair', size: 'N/A', price: 4500, imageUrl: img('1510127034890-ba27508e9f1c') },
  { title: 'Laptop', description: 'Lightly used laptop, good for study and work.', category: 'electronics', condition: 'good', size: 'N/A', price: 35000, imageUrl: img('1773332611612-ffdaa753afb1') },

  // furniture
  { title: 'Bookshelf', description: 'Small wooden bookshelf, 3 tiers.', category: 'furniture', condition: 'good', size: 'N/A', price: 1500, imageUrl: img('1593430980369-68efc5a5eb34') },
  { title: 'Wooden Chair', description: 'Sturdy wooden chair, minor scuffs.', category: 'furniture', condition: 'fair', size: 'N/A', price: 900, imageUrl: img('1598300042247-d088f8ab3a91') },
  { title: 'Study Desk', description: 'Compact study desk, perfect for a small room.', category: 'furniture', condition: 'good', size: 'N/A', price: 2800, imageUrl: img('1616400619175-5beda3a17896') },

  // books
  { title: 'Stack of Novels', description: 'Bundle of five paperback novels.', category: 'books', condition: 'good', size: 'N/A', price: 400, imageUrl: img('1610116306796-6fea9f4fae38') },
  { title: 'Classic Novel', description: 'Well-loved paperback classic.', category: 'books', condition: 'fair', size: 'N/A', price: 150, imageUrl: img('1541963463532-d68292c34b19') },

  // other
  { title: 'Acoustic Guitar', description: 'Six-string acoustic guitar, recently restrung.', category: 'other', condition: 'good', size: 'N/A', price: 6000, imageUrl: img('1510915361894-db8b60106cb1') },
  { title: 'Backpack', description: 'Durable backpack, plenty of storage.', category: 'other', condition: 'like-new', size: 'N/A', price: 1100, imageUrl: img('1553062407-98eeb64c6a62') },
];

async function seed() {
  await connectDB();

  let seller = await User.findOne({ email: 'seller@thriftnepal.com' });
  if (!seller) {
    seller = await User.create({
      name: 'Demo Seller',
      email: 'seller@thriftnepal.com',
      password: 'password123',
      role: 'seller',
    });
  }

  await Item.deleteMany({});
  await Item.insertMany(sampleItems.map((item) => ({ ...item, seller: seller._id })));

  console.log(`Seeded database with demo seller and ${sampleItems.length} items.`);
  console.log('Login with seller@thriftnepal.com / password123');
  process.exit(0);
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});
