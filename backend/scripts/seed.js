require('dotenv').config();
const connectDB = require('../config/db');
const User = require('../models/User');
const Task = require('../models/Task');

const seedData = async () => {
  try {
    // Establish database connection
    await connectDB();

    console.log('Clearing MongoDB database users and tasks...');
    await User.deleteMany({});
    await Task.deleteMany({});
    console.log('MongoDB collections cleared.');

    console.log('Creating demo user in MongoDB...');
    const demoUser = await User.create({
      name: 'Demo User',
      email: 'demo@example.com',
      password: 'password123', // Hashed automatically inside User model pre-save hook
    });

    console.log(`Demo user created: ${demoUser.email} (Password: password123)`);

    // Create dates relative to today
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);

    const today = new Date();

    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);

    const inTwoDays = new Date();
    inTwoDays.setDate(inTwoDays.getDate() + 2);

    const inThreeDays = new Date();
    inThreeDays.setDate(inThreeDays.getDate() + 3);

    const inFiveDays = new Date();
    inFiveDays.setDate(inFiveDays.getDate() + 5);

    const inSevenDays = new Date();
    inSevenDays.setDate(inSevenDays.getDate() + 7);

    // Create dummy tasks
    console.log('Seeding tasks into MongoDB...');
    const tasks = [
      {
        user: demoUser._id,
        title: 'Setup development server & database',
        description: 'Initialize Node.js/Express repository, configure MongoDB connection, and verify connectivity.',
        status: 'Completed',
        priority: 'High',
        dueDate: yesterday,
      },
      {
        user: demoUser._id,
        title: 'Implement JWT Authentication & User Routes',
        description: 'Create user registration, login controllers, write bcrypt hashing routines, and protect paths with auth middleware.',
        status: 'Completed',
        priority: 'High',
        dueDate: today,
      },
      {
        user: demoUser._id,
        title: 'Design Dashboard Metrics & Visual Charts',
        description: 'Build premium UI analytics dashboard displaying tasks breakdown, completed vs pending lists, and priority stats.',
        status: 'In Progress',
        priority: 'High',
        dueDate: tomorrow,
      },
      {
        user: demoUser._id,
        title: 'Connect React Frontend Forms to Express API',
        description: 'Implement login, register, and CRUD handlers using Axios to exchange JSON web tokens and payload data.',
        status: 'In Progress',
        priority: 'Medium',
        dueDate: inTwoDays,
      },
      {
        user: demoUser._id,
        title: 'Review Responsive Design & CSS Glassmorphism',
        description: 'Perform styling inspection on multiple device viewports. Add emerald glow colors and hover animation frames.',
        status: 'Pending',
        priority: 'Low',
        dueDate: inThreeDays,
      },
      {
        user: demoUser._id,
        title: 'Document AWS EC2 Nginx & PM2 Deployments',
        description: 'Write step-by-step guides for domain routing, configuring Nginx virtual hosts, configuring SSL, and run-looping PM2.',
        status: 'Pending',
        priority: 'High',
        dueDate: inFiveDays,
      },
      {
        user: demoUser._id,
        title: 'Conduct End-to-End Integration Testing',
        description: 'Execute QA cycles on login session tokens, token validation logic, task searches, and category filter sets.',
        status: 'Pending',
        priority: 'Low',
        dueDate: inSevenDays,
      },
      {
        user: demoUser._id,
        title: 'Refactor Code and Perform Linter Sweep',
        description: 'Optimize directory assets, clean up debugging print lines, consolidate API handlers, and format files.',
        status: 'Pending',
        priority: 'Medium',
        dueDate: inSevenDays,
      },
    ];

    for (const task of tasks) {
      await Task.create(task);
    }
    
    console.log(`Seeded ${tasks.length} tasks successfully into MongoDB.`);
    console.log('MongoDB database seeding completed successfully!');
    process.exit(0);
  } catch (error) {
    console.error('Seeding process failed:', error.message);
    process.exit(1);
  }
};

seedData();
