const mongoose = require('mongoose');

const productSchema = new mongoose.Schema(
    {
        name: { type: String, required: true, trim: true },
        brand: { type: String, required: true, trim: true },
        price: { type: Number, required: true, min: 0 },
        description: { type: String, default: null },
        image: { type: String, default: null },
        inStock: { type: Boolean, default: true }
    },
    { timestamps: true }
);

module.exports = mongoose.model('Product', productSchema);
