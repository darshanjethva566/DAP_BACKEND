// Run this in MongoDB shell (mongo) or execute with: mongo doctor-app mongodb-fix.js

// Drop the existing problematic index that's causing the duplicate key errors
db.users.dropIndex("clientCode_1");

// Create a new partial index that only enforces uniqueness for client records
// This allows multiple users to have the same clientCode
db.users.createIndex(
    { clientCode: 1 },
    {
        unique: true,
        partialFilterExpression: { role: "client" }
    }
);

// Confirm indexes after changes
db.users.getIndexes();

// Output a success message
print("Index successfully updated! Now multiple users can register with the same clientCode."); 