#!/usr/bin/env python3
"""
Populate missing transactional tables for all benchmarks
Completes the data population for orders, trades, and events
"""

import singlestoredb as s2
import os
import random
import datetime
from dotenv import load_dotenv

def get_connection():
    load_dotenv()
    return s2.connect(
        host=os.getenv('LOCAL_SINGLESTORE_HOST', 'localhost'),
        port=int(os.getenv('LOCAL_SINGLESTORE_PORT', 3306)),
        user=os.getenv('LOCAL_SINGLESTORE_USER', 'root'),
        password=os.getenv('LOCAL_SINGLESTORE_PASSWORD', 'root'),
        database=os.getenv('LOCAL_SINGLESTORE_DATABASE', 'benchmark_db')
    )

def populate_tpc_c_orders(cursor, conn):
    """Populate TPC-C Orders, Order Lines, New Orders, and History tables"""
    print("Populating TPC-C transactional tables...")

    # Generate orders (300,000 orders - 10x scale)
    print("  - Orders (300,000)...")
    cursor.execute("TRUNCATE tpc_c_orders")

    orders = []
    order_lines = []
    new_orders = []
    history = []

    order_id = 1

    for w_id in range(1, 101):  # 100 warehouses
        for d_id in range(1, 11):  # 10 districts per warehouse
            for _ in range(300):  # 300 orders per district
                c_id = random.randint(1, 3000)  # Random customer
                entry_date = datetime.datetime.now() - datetime.timedelta(days=random.randint(0, 365))
                carrier_id = random.randint(1, 10) if random.random() > 0.1 else None
                ol_cnt = random.randint(5, 15)

                orders.append((
                    order_id, d_id, w_id, c_id, entry_date, carrier_id, ol_cnt, 1
                ))

                # Generate order lines for this order
                for ol_number in range(1, ol_cnt + 1):
                    i_id = random.randint(1, 10000)
                    supply_w_id = w_id if random.random() > 0.01 else random.randint(1, 100)
                    delivery_d = entry_date + datetime.timedelta(days=random.randint(1, 30)) if carrier_id else None
                    quantity = random.randint(1, 10)
                    amount = round(random.uniform(0.01, 9999.99), 2)

                    order_lines.append((
                        order_id, d_id, w_id, ol_number, i_id, supply_w_id,
                        delivery_d, quantity, amount, f'DIST{random.randint(1,10):02d}'
                    ))

                # Add to new orders if not delivered
                if carrier_id is None:
                    new_orders.append((order_id, d_id, w_id))

                # Generate history record
                h_amount = round(random.uniform(10.00, 5000.00), 2)
                h_date = entry_date + datetime.timedelta(minutes=random.randint(-60, 60))
                history.append((
                    c_id, d_id, w_id, d_id, w_id, h_date, h_amount, f'HIST{order_id}'
                ))

                order_id += 1

                # Batch commit every 5000 orders
                if len(orders) >= 5000:
                    cursor.executemany("""
                        INSERT INTO tpc_c_orders
                        (o_id, o_d_id, o_w_id, o_c_id, o_entry_d, o_carrier_id, o_ol_cnt, o_all_local)
                        VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
                    """, orders)

                    cursor.executemany("""
                        INSERT INTO tpc_c_order_lines
                        (ol_o_id, ol_d_id, ol_w_id, ol_number, ol_i_id, ol_supply_w_id,
                         ol_delivery_d, ol_quantity, ol_amount, ol_dist_info)
                        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                    """, order_lines)

                    if new_orders:
                        cursor.executemany("""
                            INSERT INTO tpc_c_new_orders (no_o_id, no_d_id, no_w_id)
                            VALUES (%s,%s,%s)
                        """, new_orders)

                    cursor.executemany("""
                        INSERT INTO tpc_c_history
                        (h_c_id, h_c_d_id, h_c_w_id, h_d_id, h_w_id, h_date, h_amount, h_data)
                        VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
                    """, history)

                    conn.commit()
                    print(f"    Committed {len(orders)} orders with {len(order_lines)} order lines")

                    orders = []
                    order_lines = []
                    new_orders = []
                    history = []

    # Final commit
    if orders:
        cursor.executemany("""
            INSERT INTO tpc_c_orders
            (o_id, o_d_id, o_w_id, o_c_id, o_entry_d, o_carrier_id, o_ol_cnt, o_all_local)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
        """, orders)

        cursor.executemany("""
            INSERT INTO tpc_c_order_lines
            (ol_o_id, ol_d_id, ol_w_id, ol_number, ol_i_id, ol_supply_w_id,
             ol_delivery_d, ol_quantity, ol_amount, ol_dist_info)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, order_lines)

        if new_orders:
            cursor.executemany("""
                INSERT INTO tpc_c_new_orders (no_o_id, no_d_id, no_w_id)
                VALUES (%s,%s,%s)
            """, new_orders)

        cursor.executemany("""
            INSERT INTO tpc_c_history
            (h_c_id, h_c_d_id, h_c_w_id, h_d_id, h_w_id, h_date, h_amount, h_data)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
        """, history)

        conn.commit()

def populate_tpc_e_trades(cursor, conn):
    """Populate TPC-E Trade and Market Watch tables"""
    print("Populating TPC-E transactional tables...")

    # Get existing securities for trades
    cursor.execute("SELECT s_symb FROM tpc_e_security LIMIT 1000")
    securities = [row[0] for row in cursor.fetchall()]

    # Get existing customer accounts
    cursor.execute("SELECT ca_id FROM tpc_e_customer_account LIMIT 20000")
    accounts = [row[0] for row in cursor.fetchall()]

    # Generate trades (100,000 trades - 10x scale)
    print("  - Trades (100,000)...")
    cursor.execute("TRUNCATE tpc_e_trade")

    trades = []
    market_watch = []

    for trade_id in range(1, 100001):
        symbol = random.choice(securities)
        account = random.choice(accounts)
        trade_date = datetime.datetime.now() - datetime.timedelta(days=random.randint(0, 365))
        quantity = random.randint(1, 1000) * 100  # Round lots
        bid_price = round(random.uniform(1.00, 500.00), 2)
        trade_price = bid_price + round(random.uniform(-0.50, 0.50), 2)

        trades.append((
            trade_id, trade_date, 'CMPT', 'TMB', True, symbol, quantity,
            bid_price, account, f'EXEC{trade_id}', trade_price,
            round(trade_price * 0.01, 2),  # charge
            round(trade_price * 0.005, 2), # commission
            round(trade_price * 0.001, 2), # tax
            True  # lifo
        ))

        # Generate market watch data
        for _ in range(random.randint(1, 5)):
            mw_date = trade_date + datetime.timedelta(minutes=random.randint(-60, 60))
            mw_price = trade_price + round(random.uniform(-5.00, 5.00), 2)
            mw_volume = random.randint(100, 10000)

            market_watch.append((
                random.randint(1, 100), symbol, mw_date, mw_price, mw_volume
            ))

        # Batch commit every 5000 trades
        if len(trades) >= 5000:
            cursor.executemany("""
                INSERT INTO tpc_e_trade
                (t_id, t_dts, t_st_id, t_tt_id, t_is_cash, t_s_symb, t_qty,
                 t_bid_price, t_ca_id, t_exec_name, t_trade_price, t_chrg, t_comm, t_tax, t_lifo)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
            """, trades)

            cursor.executemany("""
                INSERT INTO tpc_e_market_watch
                (mw_wl_id, mw_s_symb, mw_date_time, mw_price, mw_volume)
                VALUES (%s,%s,%s,%s,%s)
            """, market_watch)

            conn.commit()
            print(f"    Committed {len(trades)} trades with {len(market_watch)} market watch entries")

            trades = []
            market_watch = []

    # Final commit
    if trades:
        cursor.executemany("""
            INSERT INTO tpc_e_trade
            (t_id, t_dts, t_st_id, t_tt_id, t_is_cash, t_s_symb, t_qty,
             t_bid_price, t_ca_id, t_exec_name, t_trade_price, t_chrg, t_comm, t_tax, t_lifo)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, trades)

        cursor.executemany("""
            INSERT INTO tpc_e_market_watch
            (mw_wl_id, mw_s_symb, mw_date_time, mw_price, mw_volume)
            VALUES (%s,%s,%s,%s,%s)
        """, market_watch)

        conn.commit()

def populate_tpc_iot_events(cursor, conn):
    """Populate TPC-IoT Device Events table"""
    print("Populating TPC-IoT device events...")

    # Get existing devices
    cursor.execute("SELECT dev_id FROM tpc_iot_devices")
    devices = [row[0] for row in cursor.fetchall()]

    # Generate device events (500,000 events - 10x scale)
    print("  - Device Events (500,000)...")
    cursor.execute("TRUNCATE tpc_iot_device_events")

    events = []
    event_types = ['ERROR', 'WARNING', 'INFO', 'CRITICAL', 'MAINTENANCE']
    severities = ['HIGH', 'MEDIUM', 'LOW', 'CRITICAL']

    for _ in range(500000):
        device_id = random.choice(devices)
        event_time = datetime.datetime.now() - datetime.timedelta(days=random.randint(0, 365))
        event_type = random.choice(event_types)
        severity = random.choice(severities)
        message = f'{event_type} event on device {device_id}: {random.choice(["Sensor reading", "Battery low", "Connection lost", "Firmware update", "Calibration needed"])}'
        resolved_time = event_time + datetime.timedelta(hours=random.randint(1, 72)) if random.random() > 0.3 else None

        events.append((
            device_id, event_time, event_type, severity, message, resolved_time
        ))

        # Batch commit every 10000 events
        if len(events) >= 10000:
            cursor.executemany("""
                INSERT INTO tpc_iot_device_events
                (device_id, event_timestamp, event_type, event_severity, event_message, resolved_timestamp)
                VALUES (%s,%s,%s,%s,%s,%s)
            """, events)

            conn.commit()
            print(f"    Committed {len(events)} device events")
            events = []

    # Final commit
    if events:
        cursor.executemany("""
            INSERT INTO tpc_iot_device_events
            (device_id, event_timestamp, event_type, event_severity, event_message, resolved_timestamp)
            VALUES (%s,%s,%s,%s,%s,%s)
        """, events)
        conn.commit()

def main():
    print('🔄 Populating Missing Transactional Tables')
    print('=' * 50)

    conn = get_connection()

    try:
        with conn.cursor() as cursor:
            # Populate TPC-C transactional tables
            populate_tpc_c_orders(cursor, conn)
            print("  ✅ TPC-C transactional tables populated")

            # Populate TPC-E transactional tables
            populate_tpc_e_trades(cursor, conn)
            print("  ✅ TPC-E transactional tables populated")

            # Populate TPC-IoT events
            populate_tpc_iot_events(cursor, conn)
            print("  ✅ TPC-IoT device events populated")

        print('\n✅ All missing tables populated successfully!')

    except Exception as e:
        print(f'❌ Error: {e}')
        conn.rollback()
    finally:
        conn.close()

if __name__ == "__main__":
    main()