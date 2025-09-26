#!/usr/bin/env python3
"""
Scale TPC-IoT to 100X for realistic IoT workload testing
- 100K devices (vs current 1K)
- 50M device events (vs current 500K)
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

def scale_tpc_iot_locations(cursor, conn):
    """Scale locations to 10K (100x from 100)"""
    print("Scaling TPC-IoT Locations to 10,000...")
    cursor.execute("TRUNCATE tpc_iot_locations")

    locations = []
    cities = ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia',
              'San Antonio', 'San Diego', 'Dallas', 'San Jose', 'Austin', 'Jacksonville',
              'San Francisco', 'Columbus', 'Charlotte', 'Fort Worth', 'Indianapolis',
              'Seattle', 'Denver', 'Washington']
    countries = ['USA', 'Canada', 'Mexico', 'Brazil', 'UK', 'Germany', 'France', 'Japan', 'China', 'India']

    for loc_id in range(1, 10001):
        city = random.choice(cities)
        country = random.choice(countries)
        lat = round(random.uniform(-90, 90), 6)
        lon = round(random.uniform(-180, 180), 6)
        alt = round(random.uniform(0, 3000), 2)

        locations.append((
            loc_id, f'{city}_Site_{loc_id}', lat, lon, alt, city, country
        ))

        if len(locations) >= 5000:
            cursor.executemany("""
                INSERT INTO tpc_iot_locations
                (location_id, location_name, latitude, longitude, altitude, city, country)
                VALUES (%s,%s,%s,%s,%s,%s,%s)
            """, locations)
            conn.commit()
            print(f"    Committed {len(locations)} locations")
            locations = []

    # Final commit
    if locations:
        cursor.executemany("""
            INSERT INTO tpc_iot_locations
            (location_id, location_name, latitude, longitude, altitude, city, country)
            VALUES (%s,%s,%s,%s,%s,%s,%s)
        """, locations)
        conn.commit()

def scale_tpc_iot_devices(cursor, conn):
    """Scale devices to 100K (100x from 1K)"""
    print("Scaling TPC-IoT Devices to 100,000...")
    cursor.execute("TRUNCATE tpc_iot_devices")

    # Get available device types and locations
    cursor.execute("SELECT dev_type_id FROM tpc_iot_device_types")
    device_types = [row[0] for row in cursor.fetchall()]

    cursor.execute("SELECT location_id FROM tpc_iot_locations")
    locations = [row[0] for row in cursor.fetchall()]

    devices = []
    statuses = ['ACTIVE', 'INACTIVE', 'MAINTENANCE', 'OFFLINE']
    firmware_versions = ['v1.0.1', 'v1.0.2', 'v1.1.0', 'v1.1.1', 'v1.2.0', 'v2.0.0']

    for dev_id in range(1, 100001):
        dev_type = random.choice(device_types)
        location = random.choice(locations)
        install_date = datetime.date.today() - datetime.timedelta(days=random.randint(1, 1095))
        status = random.choice(statuses)
        firmware = random.choice(firmware_versions)

        devices.append((
            dev_id, dev_type, location, f'Device_{dev_id}',
            install_date, status, firmware
        ))

        if len(devices) >= 10000:
            cursor.executemany("""
                INSERT INTO tpc_iot_devices
                (dev_id, dev_type_id, location_id, dev_name, installation_date, status, firmware_version)
                VALUES (%s,%s,%s,%s,%s,%s,%s)
            """, devices)
            conn.commit()
            print(f"    Committed {len(devices)} devices")
            devices = []

    # Final commit
    if devices:
        cursor.executemany("""
            INSERT INTO tpc_iot_devices
            (dev_id, dev_type_id, location_id, dev_name, installation_date, status, firmware_version)
            VALUES (%s,%s,%s,%s,%s,%s,%s)
        """, devices)
        conn.commit()

def scale_tpc_iot_events(cursor, conn):
    """Scale device events to 50M (100x from 500K)"""
    print("Scaling TPC-IoT Device Events to 50,000,000...")
    cursor.execute("TRUNCATE tpc_iot_device_events")

    # Get all device IDs
    cursor.execute("SELECT dev_id FROM tpc_iot_devices")
    devices = [row[0] for row in cursor.fetchall()]
    print(f"    Found {len(devices)} devices to generate events for")

    event_types = ['ERROR', 'WARNING', 'INFO', 'CRITICAL', 'MAINTENANCE', 'SENSOR_READ',
                   'BATTERY_LOW', 'CONNECTION_LOST', 'FIRMWARE_UPDATE', 'CALIBRATION']
    severities = ['HIGH', 'MEDIUM', 'LOW', 'CRITICAL']

    events = []
    total_events = 0
    target_events = 50000000

    while total_events < target_events:
        device_id = random.choice(devices)

        # Generate event time (spread over last 2 years)
        days_back = random.randint(0, 730)
        hours_back = random.randint(0, 23)
        minutes_back = random.randint(0, 59)
        event_time = datetime.datetime.now() - datetime.timedelta(
            days=days_back, hours=hours_back, minutes=minutes_back
        )

        event_type = random.choice(event_types)
        severity = random.choice(severities)

        # Generate realistic messages based on event type
        if event_type == 'ERROR':
            message = f'Error code {random.randint(1000, 9999)}: {random.choice(["Sensor malfunction", "Data corruption", "Network timeout"])}'
        elif event_type == 'WARNING':
            message = f'Warning: {random.choice(["High temperature", "Low signal strength", "Memory usage above 80%"])}'
        elif event_type == 'BATTERY_LOW':
            message = f'Battery level at {random.randint(5, 20)}%'
        elif event_type == 'SENSOR_READ':
            message = f'Sensor reading: {round(random.uniform(0, 100), 2)}'
        else:
            message = f'{event_type} event on device {device_id}'

        # 70% chance of resolution for non-INFO events
        resolved_time = None
        if event_type != 'INFO' and random.random() > 0.3:
            resolved_time = event_time + datetime.timedelta(
                hours=random.randint(1, 168)  # 1 hour to 1 week
            )

        events.append((
            device_id, event_time, event_type, severity, message, resolved_time
        ))

        total_events += 1

        # Batch commit every 50K events for performance
        if len(events) >= 50000:
            cursor.executemany("""
                INSERT INTO tpc_iot_device_events
                (device_id, event_timestamp, event_type, event_severity, event_message, resolved_timestamp)
                VALUES (%s,%s,%s,%s,%s,%s)
            """, events)
            conn.commit()
            print(f"    Committed {len(events)} events (Total: {total_events:,}/{target_events:,})")
            events = []

    # Final commit
    if events:
        cursor.executemany("""
            INSERT INTO tpc_iot_device_events
            (device_id, event_timestamp, event_type, event_severity, event_message, resolved_timestamp)
            VALUES (%s,%s,%s,%s,%s,%s)
        """, events)
        conn.commit()
        print(f"    Final commit: {len(events)} events")

def main():
    print('🔄 Scaling TPC-IoT to 100X (Realistic IoT Scale)')
    print('=' * 60)

    conn = get_connection()

    try:
        with conn.cursor() as cursor:
            # Scale locations first (needed for devices)
            scale_tpc_iot_locations(cursor, conn)
            print("  ✅ Locations scaled to 10,000")

            # Scale devices (needed for events)
            scale_tpc_iot_devices(cursor, conn)
            print("  ✅ Devices scaled to 100,000")

            # Scale events (the main data volume)
            scale_tpc_iot_events(cursor, conn)
            print("  ✅ Device events scaled to 50,000,000")

        print('\n✅ TPC-IoT scaled to 100X successfully!')
        print('  📊 Final TPC-IoT Scale:')
        print('    - Locations: 10,000')
        print('    - Devices: 100,000')
        print('    - Events: 50,000,000')
        print('    - Total IoT records: ~50.1M')

    except Exception as e:
        print(f'❌ Error: {e}')
        conn.rollback()
    finally:
        conn.close()

if __name__ == "__main__":
    main()