import argparse
import getpass
import pymysql
from tabulate import tabulate

def parse_args():
    parser = argparse.ArgumentParser(description="Connect to a MySQL database")
    parser.add_argument("--host", default="localhost", help="MySQL host (default: localhost)")
    parser.add_argument("--port", type=int, default=3306, help="MySQL port (default: 3306)")
    parser.add_argument("-u", "--user", required=True, help="MySQL username")
    parser.add_argument("-p", "--password", help="MySQL password (omit to be prompted)")
    parser.add_argument("-d", "--database", required=True, help="Database name")
    return parser.parse_args()

def list_page(cur):

    print()
    print("Query:")
    print("\tSELECT * FROM Products;\n")

    cur.execute("SELECT * FROM Products")
    rows = cur.fetchall()
    print(tabulate(rows, headers="keys", tablefmt="grid", colalign=("center",) * len(rows)))

def filter_list(cur):
    
    print()
    cur.execute("SELECT * FROM Customer")
    rows = cur.fetchall()
    print(tabulate(rows, headers="keys", tablefmt="grid", colalign=("center",) * len(rows)))
    
    print()
    input1 = input("Enter a first name: ")
    input2 = input("Enter a last name: ")
    input3 = input("Enter an email: ")

    print("\nQuery:")
    print("""\tSELECT Customer_ID, First_Name, Last_Name, Email, Rewards
        FROM Customer
        WHERE First_Name LIKE %s OR Last_Name LIKE %s OR Email LIKE %s
        ORDER BY Customer_ID;\n""")

    cur.execute("""SELECT Customer_ID, First_Name, Last_Name, Email, Rewards
               FROM Customer
               WHERE First_Name LIKE %s OR Last_Name LIKE %s OR Email LIKE %s
               ORDER BY Customer_ID""",
            (f"%{input1}%", f"%{input2}%", f"%{input3}%"))
    rows = cur.fetchall()

    if not rows:
        print("No matches found.")
    
    print(tabulate(rows, headers="keys", tablefmt="grid", colalign=("center",) * len(rows)))

def report(cur):

    print("\nQuery:")
    print("""\tSELECT c.Customer_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS customer,
        COUNT(DISTINCT o.Order_Number) AS orders_placed,
        SUM(oi.Quantity) AS items_bought
        FROM Customer c
        JOIN Orders o       ON o.Customer_ID = c.Customer_ID
        JOIN OrderItems oi  ON oi.Order_Number = o.Order_Number
        GROUP BY c.Customer_ID, c.First_Name, c.Last_Name
        HAVING COUNT(DISTINCT o.Order_Number) >= 2
        ORDER BY orders_placed DESC, items_bought DESC;\n""")

    cur.execute(
    """SELECT c.Customer_ID, CONCAT(c.First_Name, ' ', c.Last_Name) AS customer,
       COUNT(DISTINCT o.Order_Number) AS orders_placed,
       SUM(oi.Quantity) AS items_bought
       FROM Customer c
       JOIN Orders o       ON o.Customer_ID = c.Customer_ID
       JOIN OrderItems oi  ON oi.Order_Number = o.Order_Number
       GROUP BY c.Customer_ID, c.First_Name, c.Last_Name
       HAVING COUNT(DISTINCT o.Order_Number) >= 2
       ORDER BY orders_placed DESC, items_bought DESC""")

    rows = cur.fetchall()

    print(tabulate(rows, headers="keys", tablefmt="grid", colalign=("center",) * len(rows)))

def add_to_table(con, cur):
    print("\nBefore insertion")
    cur.execute("SELECT * FROM Orders")
    rows = cur.fetchall()
    print(tabulate(rows, headers="keys", tablefmt="grid", colalign=("center",) * len(rows)))
    
    print()
    input1 = input("Enter an order number: ")
    input2 = input("Enter a customer id: ")
    input3 = input("Enter an employee id: ")
    input4 = input("Enter a payment (Cash | Card): ")
    input5 = input("Enter the date it was ordered (yyyy-mm-dd): ")

    
    

    try:
        cur.execute(""" 
                    INSERT INTO Orders (Order_Number, Customer_ID, Employee_ID, Payment, Date_Ordered)
                    VALUES (%s, %s, %s, %s, %s)""",
                    (f"{input1}", f"{input2}", f"{input3}", f"{input4}", f"{input5}"))
        con.commit()
    except pymysql.MySQLError as e:
        print("\nError occured, no insertion made")
        print(f"Error: {e.args[1]}")
        return

    print("""\tINSERT INTO Orders (Order_Number, Customer_ID, Employee_ID, Payment, Date_Ordered)
        VALUES (%s, %s, %s, %s, %s);\n""")

    print("After insertion")
    cur.execute("SELECT * FROM Orders")
    rows = cur.fetchall()
    print(tabulate(rows, headers="keys", tablefmt="grid", colalign=("center",) * len(rows)))

def main():
    args = parse_args()

    # Prompt securely if no password was given on the command line
    password = args.password or getpass.getpass("Password: ")

    try:
        connection = pymysql.connect(
            host=args.host,
            port=args.port,
            user=args.user,
            password=password,
            database=args.database,
            charset="utf8mb4",
            cursorclass=pymysql.cursors.DictCursor,
            connect_timeout=10,
        )
    except pymysql.MySQLError as e:
        print(f"Connection failed: {e}")
        return

    with connection:
        with connection.cursor() as cursor:


            while True:
                print()
                print("Menu")
                print("1. List page")
                print("2. Filter List")
                print("3. Report")
                print("4. Add to Table")
                user_input = input("Enter 'quit' to exit: ")

                if user_input == "1":
                    list_page(cursor)               
                if user_input == "2":
                    filter_list(cursor)

                if user_input == "3":
                    report(cursor)

                if user_input == "4":
                    add_to_table(connection, cursor)

                if user_input == "quit":
                    break


if __name__ == "__main__":
    main()