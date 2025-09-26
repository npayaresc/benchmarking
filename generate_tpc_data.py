#!/usr/bin/env python3

import mysql.connector
import singlestoredb as s2
import random
import string
from datetime import datetime, timedelta
import argparse
from faker import Faker

fake = Faker()

class TPCDataGenerator:
    def __init__(self, host='localhost', port=3306, database='benchmark_db',
                 user='benchmark_user', password='benchmark_pass'):
        self.config = {
            'host': host,
            'port': port,
            'database': database,
            'user': user,
            'password': password,
            'autocommit': False
        }

        # Use SingleStore native connector if port 3306 (SingleStore default)
        if port == 3306 and user == 'root':
            self.conn = s2.connect(
                host=host, port=port, database=database,
                user=user, password=password, autocommit=False
            )
        else:
            self.conn = mysql.connector.connect(**self.config)
        self.cursor = self.conn.cursor()

    def generate_customers(self, count=1000):
        """Generate additional customer records"""
        print(f"Generating {count} customers...")

        # Get warehouse and district IDs
        self.cursor.execute("SELECT id FROM warehouses")
        warehouse_ids = [row[0] for row in self.cursor.fetchall()]

        self.cursor.execute("SELECT id, warehouse_id FROM districts")
        districts = self.cursor.fetchall()

        customers_data = []
        for i in range(count):
            district = random.choice(districts)
            customers_data.append((
                district[1],  # warehouse_id
                district[0],  # district_id
                fake.first_name(),
                fake.first_name()[0],
                fake.last_name(),
                fake.street_address(),
                fake.city(),
                fake.state_abbr(),
                fake.zipcode(),
                fake.phone_number()[:20],
                fake.email(),
                random.choice(['GC', 'BC']),
                random.uniform(10000, 100000),
                random.uniform(0, 0.2),
                random.uniform(0, 5000),
                random.uniform(0, 10000),
                random.randint(0, 50),
                random.randint(0, 20),
                fake.text(200)
            ))

            if (i + 1) % 100 == 0:
                self.cursor.executemany("""
                    INSERT INTO customers (warehouse_id, district_id, first_name, middle_name,
                    last_name, street_1, city, state, zip, phone, email, credit, credit_limit,
                    discount, balance, ytd_payment, payment_count, delivery_count, data)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                """, customers_data)
                self.conn.commit()
                customers_data = []
                print(f"  Inserted {i + 1} customers...")

        if customers_data:
            self.cursor.executemany("""
                INSERT INTO customers (warehouse_id, district_id, first_name, middle_name,
                last_name, street_1, city, state, zip, phone, email, credit, credit_limit,
                discount, balance, ytd_payment, payment_count, delivery_count, data)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, customers_data)
            self.conn.commit()

    def generate_products(self, count=1000):
        """Generate additional product records"""
        print(f"Generating {count} products...")

        categories = ['Electronics', 'Clothing', 'Books', 'Sports', 'Home', 'Garden', 'Toys', 'Food', 'Health', 'Automotive']
        brands = [f'Brand{chr(65+i)}' for i in range(26)]
        types = ['STANDARD', 'PREMIUM', 'ECONOMY', 'DELUXE']
        containers = ['BOX', 'BAG', 'CASE', 'PACK', 'BOTTLE', 'JAR']

        products_data = []
        for i in range(count):
            price = random.uniform(1, 1000)
            products_data.append((
                fake.catch_phrase()[:200],
                fake.text(200),
                price,
                random.randint(10, 1000),
                random.choice(categories),
                random.choice(brands),
                random.choice(types),
                random.randint(1, 50),
                random.choice(containers),
                price * random.uniform(1.1, 1.5)
            ))

            if (i + 1) % 100 == 0:
                self.cursor.executemany("""
                    INSERT INTO products (name, description, price, stock_quantity, category,
                    brand, type, size, container, retail_price)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                """, products_data)
                self.conn.commit()
                products_data = []
                print(f"  Inserted {i + 1} products...")

        if products_data:
            self.cursor.executemany("""
                INSERT INTO products (name, description, price, stock_quantity, category,
                brand, type, size, container, retail_price)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, products_data)
            self.conn.commit()

    def generate_orders(self, count=5000):
        """Generate order records with items"""
        print(f"Generating {count} orders...")

        # Get IDs
        self.cursor.execute("SELECT id, warehouse_id, district_id FROM customers")
        customers = self.cursor.fetchall()

        self.cursor.execute("SELECT id, price FROM products")
        products = self.cursor.fetchall()

        self.cursor.execute("SELECT id FROM suppliers")
        suppliers = [row[0] for row in self.cursor.fetchall()]

        statuses = ['pending', 'processing', 'completed', 'cancelled']
        priorities = ['LOW', 'MEDIUM', 'HIGH', 'URGENT']

        for i in range(count):
            customer = random.choice(customers)
            num_items = random.randint(1, 10)
            order_date = fake.date_time_between(start_date='-1y', end_date='now')

            # Insert order
            self.cursor.execute("""
                INSERT INTO orders (customer_id, user_id, warehouse_id, district_id,
                total_amount, status, order_date, order_line_count, all_local,
                entry_date, priority, ship_priority, comment)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (
                customer[0],  # customer_id
                random.randint(1, 5),  # user_id (legacy)
                customer[1],  # warehouse_id
                customer[2],  # district_id
                0,  # total_amount (will update)
                random.choice(statuses),
                order_date,
                num_items,
                random.randint(0, 1),
                order_date,
                random.choice(priorities),
                random.randint(0, 5),
                fake.text(100)
            ))

            order_id = self.cursor.lastrowid

            # Insert order items
            total_amount = 0
            items_data = []
            selected_products = random.sample(products, min(num_items, len(products)))

            for product in selected_products:
                quantity = random.randint(1, 10)
                amount = float(product[1]) * quantity
                total_amount += amount

                items_data.append((
                    order_id,
                    product[0],  # product_id
                    quantity,
                    product[1],  # price
                    customer[1],  # warehouse_id
                    order_date + timedelta(days=random.randint(1, 7)) if random.random() > 0.3 else None,
                    amount,
                    random.choice(suppliers) if suppliers else None,
                    fake.text(24)
                ))

            self.cursor.executemany("""
                INSERT INTO order_items (order_id, product_id, quantity, price,
                warehouse_id, delivery_date, amount, supplier_id, dist_info)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, items_data)

            # Update order total
            self.cursor.execute(
                "UPDATE orders SET total_amount = %s WHERE id = %s",
                (total_amount, order_id)
            )

            # Add to new_orders if pending
            if random.random() > 0.7:
                self.cursor.execute("""
                    INSERT INTO new_orders (order_id, district_id, warehouse_id)
                    VALUES (%s, %s, %s)
                """, (order_id, customer[2], customer[1]))

            if (i + 1) % 100 == 0:
                self.conn.commit()
                print(f"  Created {i + 1} orders...")

        self.conn.commit()

    def generate_stock_updates(self):
        """Update stock levels for all warehouse-product combinations"""
        print("Updating stock levels...")

        self.cursor.execute("SELECT id FROM warehouses")
        warehouses = [row[0] for row in self.cursor.fetchall()]

        self.cursor.execute("SELECT id FROM products ORDER BY id DESC LIMIT 1000")
        products = [row[0] for row in self.cursor.fetchall()]

        stock_data = []
        for warehouse_id in warehouses:
            for product_id in products:
                stock_data.append((
                    warehouse_id,
                    product_id,
                    random.randint(100, 2000),
                    random.randint(0, 100),
                    random.randint(0, 50),
                    fake.text(500)
                ))

        # Use INSERT IGNORE to skip existing combinations
        self.cursor.executemany("""
            INSERT IGNORE INTO stock (warehouse_id, product_id, quantity, ytd_orders,
            order_count, data)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, stock_data)
        self.conn.commit()
        print(f"  Updated stock for {len(stock_data)} warehouse-product combinations")

    def generate_history(self, count=10000):
        """Generate payment history records"""
        print(f"Generating {count} payment history records...")

        self.cursor.execute("SELECT id, warehouse_id, district_id FROM customers")
        customers = self.cursor.fetchall()

        self.cursor.execute("SELECT id FROM orders WHERE status = 'completed'")
        orders = [row[0] for row in self.cursor.fetchall()]

        history_data = []
        for i in range(count):
            customer = random.choice(customers)
            history_data.append((
                customer[0],  # customer_id
                customer[2],  # district_id
                customer[1],  # warehouse_id
                random.choice(orders) if orders and random.random() > 0.3 else None,
                random.uniform(10, 1000),
                fake.text(200),
                fake.date_time_between(start_date='-1y', end_date='now')
            ))

            if (i + 1) % 1000 == 0:
                self.cursor.executemany("""
                    INSERT INTO history (customer_id, district_id, warehouse_id,
                    order_id, amount, data, payment_date)
                    VALUES (%s, %s, %s, %s, %s, %s, %s)
                """, history_data)
                self.conn.commit()
                history_data = []
                print(f"  Inserted {i + 1} history records...")

        if history_data:
            self.cursor.executemany("""
                INSERT INTO history (customer_id, district_id, warehouse_id,
                order_id, amount, data, payment_date)
                VALUES (%s, %s, %s, %s, %s, %s, %s)
            """, history_data)
            self.conn.commit()

    def generate_suppliers(self, count=50):
        """Generate additional supplier records"""
        print(f"Generating {count} suppliers...")

        self.cursor.execute("SELECT id FROM nations")
        nations = [row[0] for row in self.cursor.fetchall()]

        suppliers_data = []
        for i in range(count):
            suppliers_data.append((
                fake.company()[:100],
                fake.address()[:200],
                random.choice(nations),
                fake.phone_number()[:20],
                random.uniform(10000, 500000),
                fake.text(200)
            ))

        self.cursor.executemany("""
            INSERT INTO suppliers (name, address, nation_id, phone, account_balance, comment)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, suppliers_data)
        self.conn.commit()

    def generate_part_suppliers(self):
        """Generate part-supplier relationships"""
        print("Generating part-supplier relationships...")

        self.cursor.execute("SELECT id, price FROM products")
        products = self.cursor.fetchall()

        self.cursor.execute("SELECT id FROM suppliers")
        suppliers = [row[0] for row in self.cursor.fetchall()]

        ps_data = []
        for product in products:
            # Each product supplied by 1-5 random suppliers
            num_suppliers = random.randint(1, min(5, len(suppliers)))
            selected_suppliers = random.sample(suppliers, num_suppliers)

            for supplier_id in selected_suppliers:
                ps_data.append((
                    product[0],  # part_id
                    supplier_id,
                    random.randint(10, 1000),
                    float(product[1]) * random.uniform(0.4, 0.8),
                    fake.text(100)
                ))

        # Use INSERT IGNORE to skip existing combinations
        self.cursor.executemany("""
            INSERT IGNORE INTO part_suppliers (part_id, supplier_id, availability,
            supply_cost, comment)
            VALUES (%s, %s, %s, %s, %s)
        """, ps_data)
        self.conn.commit()
        print(f"  Created {len(ps_data)} part-supplier relationships")

    def close(self):
        self.cursor.close()
        self.conn.close()

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='Generate TPC benchmark data')
    parser.add_argument('--host', default='localhost', help='MySQL host')
    parser.add_argument('--port', type=int, default=3306, help='MySQL port')
    parser.add_argument('--database', default='benchmark_db', help='Database name')
    parser.add_argument('--user', default='benchmark_user', help='Database user')
    parser.add_argument('--password', default='benchmark_pass', help='Database password')
    parser.add_argument('--customers', type=int, default=1000, help='Number of customers to generate')
    parser.add_argument('--products', type=int, default=1000, help='Number of products to generate')
    parser.add_argument('--orders', type=int, default=5000, help='Number of orders to generate')
    parser.add_argument('--history', type=int, default=10000, help='Number of history records to generate')
    parser.add_argument('--suppliers', type=int, default=50, help='Number of suppliers to generate')

    args = parser.parse_args()

    generator = TPCDataGenerator(
        host=args.host,
        port=args.port,
        database=args.database,
        user=args.user,
        password=args.password
    )

    try:
        print("Starting TPC data generation...")
        print("="*60)

        generator.generate_suppliers(args.suppliers)
        generator.generate_customers(args.customers)
        generator.generate_products(args.products)
        generator.generate_stock_updates()
        generator.generate_part_suppliers()
        generator.generate_orders(args.orders)
        generator.generate_history(args.history)

        print("="*60)
        print("Data generation complete!")

    except Exception as e:
        print(f"Error: {e}")
    finally:
        generator.close()