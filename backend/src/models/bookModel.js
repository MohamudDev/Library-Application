const mongoose = require('mongoose');

const bookSchema = mongoose.Schema(
    {
        title: {
            type: String,
            required: [true, 'Please add a book title'],
        },
        author: {
            type: String,
            required: [true, 'Please add an author'],
        },
        isbn: {
            type: String,
            required: [true, 'Please add an ISBN'],
            unique: true,
        },
        category: {
            type: String,
            required: [true, 'Please add a category'],
        },
        coverImage: {
            type: String,
            default: 'no-image.jpg',
        },
        totalCopies: {
            type: Number,
            required: true,
            default: 1,
        },
        availableCopies: {
            type: Number,
            required: true,
            default: 1,
        },
        reservations: [
            {
                type: mongoose.Schema.Types.ObjectId,
                ref: 'User',
            },
        ],
    },
    {
        timestamps: true,
    }
);

module.exports = mongoose.model('Book', bookSchema);
