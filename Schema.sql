CREATE TABLE Employee (
    Employee_ID INTEGER PRIMARY KEY CHECK (Employee_ID > 0),
    First_Name VARCHAR(20) NOT NULL,
    Last_Name VARCHAR(20) NOT NULL,
    Hourly_Wage DECIMAL(5,2) NOT NULL CHECK (Hourly_Wage > 0.0),
    Manager_ID INTEGER,
    FOREIGN KEY (Manager_ID) REFERENCES Employee(Employee_ID)
        ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE Customer (
    Customer_ID INTEGER PRIMARY KEY CHECK (Customer_ID > 0),
    First_Name VARCHAR(20) NOT NULL,
    Last_Name VARCHAR(20) NOT NULL,
    Email VARCHAR(50) NOT NULL UNIQUE,
    Rewards INTEGER NOT NULL CHECK (Rewards >= 0)
);

CREATE TABLE Orders (
    Order_Number INTEGER PRIMARY KEY CHECK (Order_Number > 0),
    Customer_ID INTEGER NOT NULL,
    Employee_ID INTEGER NOT NULL,
    Payment VARCHAR(4) NOT NULL CHECK (Payment IN ('Card', 'Cash')),
    Date_Ordered DATE NOT NULL,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Employee_ID) REFERENCES Employee(Employee_ID) ON UPDATE CASCADE
);

CREATE TABLE Review (
    Review_ID INTEGER PRIMARY KEY CHECK (Review_ID > 0),
    Customer_ID INTEGER NOT NULL,
    Stars INTEGER NOT NULL CHECK (Stars BETWEEN 0 AND 5),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE Products (
    Product_ID INTEGER PRIMARY KEY CHECK (Product_ID > 0),
    Name VARCHAR(30) NOT NULL UNIQUE,
    Price DECIMAL(4,2) NOT NULL CHECK (Price > 0.0),
    Inventory INTEGER NOT NULL CHECK (Inventory >= 0)
);

CREATE TABLE Phone_Numbers (
    Employee_ID INTEGER NOT NULL,
    Phone_Number VARCHAR(12) NOT NULL CHECK (Phone_Number REGEXP '^[0-9]{3}-[0-9]{3}-[0-9]{4}$'),
    Type VARCHAR(5) NOT NULL CHECK (Type IN ('Work', 'Home')),
    PRIMARY KEY (Employee_ID, Phone_Number),
    FOREIGN KEY (Employee_ID) REFERENCES Employee(Employee_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE OrderItems (
    Order_Number INTEGER NOT NULL,
    Product_ID INTEGER NOT NULL,
    Quantity INTEGER NOT NULL CHECK (Quantity > 0),
    PRIMARY KEY (Order_Number, Product_ID),
    FOREIGN KEY (Order_Number) REFERENCES Orders(Order_Number)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);