const express = require('express');
const multer = require('multer');
const path = require('path');
const bcrypt = require('bcryptjs');
const Product = require('../models/Product');
const User = require('../models/User');

const router = express.Router();

// Multer setup
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, path.join(__dirname, '..', 'uploads'));
    },
    filename: function (req, file, cb) {
        const name = Date.now() + '-' + file.originalname.replace(/\s+/g, '-');
        cb(null, name);
    }
});

const upload = multer({ storage: storage });

// ============ PRODUCT ROUTES ============

// Create product
router.post('/products', upload.single('image'), async (req, res) => {
    try {
        const { name, brand, price, description, inStock } = req.body;

        if (!name || !brand || !price) {
            return res.status(400).json({ error: 'name, brand, and price are required' });
        }

        const image = req.file ? `/uploads/${req.file.filename}` : null;

        console.log('Creating product:');
        console.log('  Name:', name);
        console.log('  File:', req.file ? req.file.filename : 'none');
        console.log('  Image path:', image);

        const product = new Product({
            name,
            brand,
            price: parseFloat(price),
            description,
            image: image || undefined,
            inStock: inStock !== 'false'
        });

        await product.save();
        console.log('Product saved:', product);
        res.status(201).json(product);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Get all products
router.get('/products', async (req, res) => {
    try {
        const products = await Product.find().sort({ createdAt: -1 });
        res.json(products);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Get product by id
router.get('/products/:id', async (req, res) => {
    try {
        const product = await Product.findById(req.params.id);
        if (!product) return res.status(404).json({ error: 'Not found' });
        res.json(product);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Update product
router.put('/products/:id', upload.single('image'), async (req, res) => {
    try {
        const { name, brand, price, description, screen, processor, ram, storage, battery, camera, os, inStock } = req.body;
        const updates = {};

        if (name) updates.name = name;
        if (brand) updates.brand = brand;
        if (price) updates.price = parseFloat(price);
        if (description) updates.description = description;
        if (inStock !== undefined) updates.inStock = inStock !== 'false';

        if (req.file) updates.image = `/uploads/${req.file.filename}`;

        const product = await Product.findByIdAndUpdate(req.params.id, updates, { new: true, runValidators: true });
        if (!product) return res.status(404).json({ error: 'Not found' });
        res.json(product);
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Delete product
router.delete('/products/:id', async (req, res) => {
    try {
        const product = await Product.findByIdAndDelete(req.params.id);
        if (!product) return res.status(404).json({ error: 'Not found' });
        res.json({ ok: true });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// ============ USER SETTINGS: CHANGE PASSWORD ============

// Change password
router.post('/users/:id/change-password', async (req, res) => {
    try {
        const { currentPassword, newPassword } = req.body;

        if (!currentPassword || !newPassword) {
            return res.status(400).json({ error: 'currentPassword and newPassword are required' });
        }

        const user = await User.findById(req.params.id);
        if (!user) return res.status(404).json({ error: 'User not found' });

        // Verify current password
        const isMatch = await bcrypt.compare(currentPassword, user.password);
        if (!isMatch) return res.status(401).json({ error: 'Current password is incorrect' });

        // Hash new password
        user.password = await bcrypt.hash(newPassword, 10);
        await user.save();

        res.json({ ok: true, message: 'Password changed successfully' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Update user profile (settings)
router.put('/users/:id/profile', upload.single('image'), async (req, res) => {
    try {
        const { username, email } = req.body;
        const updates = {};

        if (username) updates.username = username;
        if (email) updates.email = email;
        if (req.file) updates.image = `/uploads/${req.file.filename}`;

        const user = await User.findByIdAndUpdate(req.params.id, updates, { new: true, runValidators: true });
        if (!user) return res.status(404).json({ error: 'Not found' });
        res.json(user);
    } catch (err) {
        console.error(err);
        if (err.code === 11000) return res.status(409).json({ error: 'Email already in use' });
        res.status(500).json({ error: 'Server error' });
    }
});

module.exports = router;
