const Book = require('../models/bookModel');

// @desc    Get all books
// @route   GET /api/books
// @access  Public
const getBooks = async (req, res, next) => {
    try {
        const keyword = req.query.keyword
            ? {
                $or: [
                    { title: { $regex: req.query.keyword, $options: 'i' } },
                    { author: { $regex: req.query.keyword, $options: 'i' } },
                    { isbn: { $regex: req.query.keyword, $options: 'i' } },
                ],
            }
            : {};

        const books = await Book.find({ ...keyword });
        res.json(books);
    } catch (error) {
        next(error);
    }
};

// @desc    Get single book
// @route   GET /api/books/:id
// @access  Public
const getBookById = async (req, res, next) => {
    try {
        const book = await Book.findById(req.params.id);

        if (book) {
            res.json(book);
        } else {
            res.status(404);
            throw new Error('Book not found');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Create a book
// @route   POST /api/books
// @access  Private/Librarian/Admin
const createBook = async (req, res, next) => {
    try {
        const { title, author, isbn, category, totalCopies, coverImage } = req.body;

        const bookExists = await Book.findOne({ isbn });

        if (bookExists) {
            res.status(400);
            throw new Error('Book with this ISBN already exists');
        }

        const book = new Book({
            title,
            author,
            isbn,
            category,
            totalCopies,
            availableCopies: totalCopies,
            coverImage: coverImage || 'no-image.jpg',
        });

        const createdBook = await book.save();
        res.status(201).json(createdBook);
    } catch (error) {
        next(error);
    }
};

// @desc    Update a book
// @route   PUT /api/books/:id
// @access  Private/Librarian/Admin
const updateBook = async (req, res, next) => {
    try {
        const { title, author, isbn, category, totalCopies, coverImage } = req.body;

        const book = await Book.findById(req.params.id);

        if (book) {
            book.title = title || book.title;
            book.author = author || book.author;
            book.isbn = isbn || book.isbn;
            book.category = category || book.category;

            if (totalCopies !== undefined) {
                const diff = totalCopies - book.totalCopies;
                book.totalCopies = totalCopies;
                book.availableCopies += diff;
            }

            book.coverImage = coverImage || book.coverImage;

            const updatedBook = await book.save();
            res.json(updatedBook);
        } else {
            res.status(404);
            throw new Error('Book not found');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Delete a book
// @route   DELETE /api/books/:id
// @access  Private/Admin
const deleteBook = async (req, res, next) => {
    try {
        const book = await Book.findById(req.params.id);

        if (book) {
            await book.deleteOne();
            res.json({ message: 'Book removed' });
        } else {
            res.status(404);
            throw new Error('Book not found');
        }
    } catch (error) {
        next(error);
    }
};

module.exports = {
    getBooks,
    getBookById,
    createBook,
    updateBook,
    deleteBook,
};
