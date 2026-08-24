-- Creating table Books
DROP TABLE IF EXISTS Books;
CREATE TABLE Books(
	Book_ID SERIAL PRIMARY KEY,
	Title VARCHAR(100),
	Author VARCHAR(100),
	Genre VARCHAR(50),
	Published_Year INT,
	Price NUMERIC(10,2),
	Stock INT
);

-- Creating table Customers
DROP TABLE IF EXISTS Customers;
CREATE TABLE Customers(
	Customer_ID SERIAL PRIMARY KEY,
	Name VARCHAR(100),
	Email VARCHAR(200),
	Phone VARCHAR(15),
	City VARCHAR(50),
	Country VARCHAR(150)
);

-- Creating table Orders
DROP TABLE IF EXISTS Orders;
CREATE TABLE Orders(
	Order_ID SERIAL PRIMARY KEY,
	Customer_ID INT REFERENCES Customers(Customer_ID),
	Book_ID INT REFERENCES Books(Book_ID),
	Order_Date DATE,
	Quantity INT,
	Total_Amount NUMERIC(10,2)
);

SELECT * FROM Books;

SELECT * FROM Customers;

SELECT * FROM Orders;

-- Importing data from Books csv file
COPY Books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock)
FROM '‪C:\Users\Admin\Desktop\OnlineBookStore\Books.csv'
CSV HEADER;

-- Importing data from Customers csv file
COPY Customers(Customer_ID, Name, Email, Phone, City, Country)
FROM 'C:\Users\Admin\Desktop\OnlineBookStore\Customers.csv'
CSV HEADER;

-- Importing data from Orders csv file
COPY Orders(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount)
FROM 'C:\Users\Admin\Desktop\OnlineBookStore\Orders.csv'
CSV HEADER;

-- Basic Questions
-- 1. Retrieve all books in the "Fiction" genre
SELECT * FROM Books WHERE genre = 'Fiction';

-- 2. Find books published after the year 1950
SELECT * FROM Books WHERE Published_Year > 1950;

-- 3. List all customers from the Canada
SELECT * FROM Customers WHERE Country = 'Canada';

-- 4. Show orders placed in November 2023
SELECT * FROM Orders WHERE Order_Date BETWEEN '2023-11-01' AND '2023-11-30';

-- 5. Retrieve the total stock of books available
SELECT SUM(stock) AS Total_Stock FROM Books;

-- 6. Find the details of the most expensive book
SELECT * FROM Books ORDER BY Price DESC LIMIT 1;
-- OR
SELECT * FROM Books WHERE Price = (SELECT MAX(Price) FROM Books) LIMIT 1;

-- 7. Show all customers who ordered more than 1 quantity of a book
select * from customers where Customer_Id in (select Customer_ID from Orders where Quantity>1);

-- 8. Retrieve all orders where the total amount exceeds $20
SELECT * FROM Orders WHERE Total_Amount > 20;

-- 9. List all genres available in the Books table
SELECT DISTINCT(Genre) FROM Books;

-- 10. Find the book with the lowest stock
SELECT * FROM Books ORDER BY Stock LIMIT 1;
-- OR
SELECT * FROM Books WHERE Stock = (SELECT MIN(Stock) FROM Books) LIMIT 1;

-- 11. Calculate the total revenue generated from all orders
SELECT SUM(Total_Amount) AS Total_Revenue FROM Orders;

-- Advance Questions
-- 12. Retrieve the total number of books sold for each genre
SELECT b.Genre, SUM(o.Quantity) AS Total_Books_Sold
FROM Orders o
JOIN Books b ON o.Book_ID = b.Book_ID
GROUP BY b.Genre; 

-- 13. Find the average price of books in the "Fantasy" genre
SELECT AVG(Price) AS Fantasy_Average_Price FROM Books WHERE Genre = 'Fantasy';

-- 14. List customers who have placed at least 2 orders
SELECT o.Customer_ID, c.Name, COUNT(o.Order_ID) AS Order_Count
FROM Orders o
JOIN Customers c ON o.Customer_ID = c.Customer_ID
GROUP BY o.Customer_ID, c.Name
HAVING COUNT(o.Order_ID) >= 2;

-- 15. Find the most frequently ordered book
SELECT o.Book_ID, b.Title, COUNT(o.Order_ID) AS Order_Count
FROM Orders o
JOIN Books b ON o.Book_Id = b.Book_ID
GROUP BY o.Book_ID, b.Title
ORDER BY Order_Count DESC LIMIT 1; 

-- 16. Show the top 3 most expensive books of 'Fantasy' Genre
SELECT * FROM BOOKS WHERE Genre = 'Fantasy' ORDER BY Price DESC LIMIT 3;

-- 17. Retrieve the total quantity of books sold by each author
SELECT b.Author, SUM(o.Quantity) AS Total_Books_Sold
FROM Orders o
JOIN Books b ON o.Book_ID = b.Book_ID
GROUP BY b.Author;

-- 18. List the cities where customers who spent over $30 are located
SELECT DISTINCT (c.City), o.Total_Amount
FROM Orders o
JOIN Customers c ON o.Customer_ID = c.Customer_ID
WHERE Total_Amount > 30;

-- 19. Find the customer who spent the most on orders
SELECT c.Customer_ID, c.Name, SUM(o.Total_Amount) AS Total_Spent
FROM Orders o
JOIN Customers c ON o.Customer_ID = c.Customer_ID
GROUP BY c.Customer_ID, c.Name
ORDER BY Total_Spent DESC
LIMIT 1;

-- 20. Calculate the stock remaining after fulfilling all orders
SELECT b.Book_ID, b.Title, b.stock, COALESCE(SUM(o.Quantity),0) AS Total_Orders, 
	b.Stock - COALESCE(SUM(o.Quantity),0) AS Remaining_Stock
FROM Books b
LEFT JOIN Orders o ON b.Book_ID = o.Book_ID
GROUP BY b.Book_ID
ORDER BY b.Book_ID;
