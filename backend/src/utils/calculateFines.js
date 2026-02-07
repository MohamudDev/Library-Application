const User = require('../models/userModel');
const connectDB = require('../config/db');
const dotenv = require('dotenv');

dotenv.config();

const calculateDailyFines = async () => {
    try {
        await connectDB();
        const today = new Date();
        const users = await User.find({
            'borrowedBooks.dueDate': { $lt: today },
            'borrowedBooks.returnDate': { $exists: false },
        });

        for (let user of users) {
            const overdueBooks = user.borrowedBooks.filter(
                (b) => b.dueDate < today && !b.returnDate
            );

            if (overdueBooks.length > 0) {
                // Increment fine for each overdue day since last check
                // Simplified: just add 5 for each overdue book today
                user.fines += overdueBooks.length * 5;
                await user.save();
                console.log(`Updated fines for user: ${user.name}`);
            }
        }
        console.log('Daily fine calculation complete.');
        process.exit();
    } catch (error) {
        console.error(error);
        process.exit(1);
    }
};

calculateDailyFines();
