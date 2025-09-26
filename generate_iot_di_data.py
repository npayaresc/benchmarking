#!/usr/bin/env python3

import mysql.connector
import singlestoredb as s2
import random
import string
from datetime import datetime, timedelta
import argparse
from faker import Faker
import uuid
import json

fake = Faker()

class IoTDIDataGenerator:
    def __init__(self, host='localhost', port=3307, database='benchmark_db',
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

    def generate_iot_data(self, device_count=100, locations_count=20, sensor_readings=10000):
        """Generate IoT benchmark data"""
        print(f"Generating IoT data...")

        # Generate Device Types
        print(f"Creating {10} device types...")
        device_types = [
            ('Temperature Sensor', 'TempCorp', 'TC-2000', 'sensor', 0.5, 60, 100, 99.5),
            ('Humidity Sensor', 'HumidTech', 'HT-150', 'sensor', 0.3, 60, 50, 98.0),
            ('Pressure Sensor', 'PressTech', 'PT-300', 'sensor', 0.8, 30, 200, 99.0),
            ('Light Sensor', 'LuxCorp', 'LC-400', 'sensor', 0.2, 120, 10, 95.0),
            ('Motion Detector', 'MotionTech', 'MT-500', 'sensor', 1.0, 1, 20, 99.9),
            ('Smart Thermostat', 'ThermoSmart', 'TS-600', 'actuator', 5.0, 10, 0, 99.0),
            ('Smart Switch', 'SwitchTech', 'ST-700', 'actuator', 2.0, 5, 0, 98.5),
            ('IoT Gateway', 'GatewayCorp', 'GC-800', 'gateway', 15.0, 0, 1000, 99.5),
            ('Edge Controller', 'EdgeTech', 'ET-900', 'controller', 25.0, 0, 500, 99.8),
            ('Environmental Monitor', 'EnviroTech', 'EM-1000', 'sensor', 3.0, 15, 300, 98.8)
        ]

        self.cursor.executemany("""
            INSERT INTO device_types (dt_name, dt_manufacturer, dt_model, dt_category,
                                    dt_power_consumption, dt_data_rate, dt_range_meters, dt_accuracy_percent)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """, device_types)

        # Generate Locations hierarchy
        print(f"Creating {locations_count} locations...")
        locations_data = []

        # Buildings (top level)
        buildings = []
        for i in range(max(3, locations_count // 7)):
            building_name = f"{fake.company()} Building"
            locations_data.append((
                None, building_name, 'building', fake.address(),
                fake.city(), fake.state(), fake.country(),
                fake.latitude(), fake.longitude(),
                random.uniform(5000, 50000), random.randint(100, 2000)
            ))
            buildings.append(len(locations_data))

        self.cursor.executemany("""
            INSERT INTO locations (loc_parent_id, loc_name, loc_type, loc_address,
                                 loc_city, loc_state, loc_country, loc_latitude, loc_longitude,
                                 loc_area_sqm, loc_capacity)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """, locations_data)

        # Get building IDs
        self.cursor.execute("SELECT loc_id FROM locations WHERE loc_type = 'building'")
        building_ids = [row[0] for row in self.cursor.fetchall()]

        # Floors and rooms
        floor_ids = []
        for building_id in building_ids:
            # Add floors
            for floor in range(1, random.randint(3, 8)):
                locations_data = [(
                    building_id, f"Floor {floor}", 'floor', None,
                    None, None, None, None, None,
                    random.uniform(1000, 5000), random.randint(50, 300)
                )]

                self.cursor.executemany("""
                    INSERT INTO locations (loc_parent_id, loc_name, loc_type, loc_address,
                                         loc_city, loc_state, loc_country, loc_latitude, loc_longitude,
                                         loc_area_sqm, loc_capacity)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                """, locations_data)
                floor_ids.append(self.cursor.lastrowid)

        # Add rooms
        room_data = []
        for floor_id in floor_ids:
            for room in range(1, random.randint(5, 15)):
                room_types = ['office', 'meeting_room', 'lab', 'storage', 'lobby']
                room_data.append((
                    floor_id, f"Room {floor_id}-{room:02d}", 'room', None,
                    None, None, None, None, None,
                    random.uniform(20, 200), random.randint(1, 50)
                ))

        if room_data:
            self.cursor.executemany("""
                INSERT INTO locations (loc_parent_id, loc_name, loc_type, loc_address,
                                     loc_city, loc_state, loc_country, loc_latitude, loc_longitude,
                                     loc_area_sqm, loc_capacity)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, room_data)

        # Get all location IDs and device type IDs
        self.cursor.execute("SELECT loc_id FROM locations")
        location_ids = [row[0] for row in self.cursor.fetchall()]

        self.cursor.execute("SELECT dt_id FROM device_types")
        device_type_ids = [row[0] for row in self.cursor.fetchall()]

        # Generate Devices
        print(f"Creating {device_count} devices...")
        devices_data = []
        for i in range(device_count):
            serial = f"DEV{random.randint(100000, 999999)}"
            device_type_id = random.choice(device_type_ids)
            location_id = random.choice(location_ids)
            name = f"Device {i+1}"
            status = random.choices(['active', 'inactive', 'maintenance', 'error'],
                                  weights=[85, 5, 5, 5])[0]
            firmware = f"v{random.randint(1,5)}.{random.randint(0,9)}.{random.randint(0,9)}"
            battery = random.uniform(10, 100) if random.random() < 0.7 else None
            network_id = f"NET_{random.randint(1000, 9999)}"

            devices_data.append((
                serial, device_type_id, location_id, name, status,
                firmware, battery, network_id
            ))

        self.cursor.executemany("""
            INSERT INTO devices (dev_serial, dev_type_id, dev_location_id, dev_name, dev_status,
                               dev_firmware_version, dev_battery_level, dev_network_id, dev_last_seen)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, NOW())
        """, devices_data)

        # Get device IDs
        self.cursor.execute("SELECT dev_id FROM devices")
        device_ids = [row[0] for row in self.cursor.fetchall()]

        # Generate Sensor Data
        print(f"Creating {sensor_readings} sensor readings...")
        sensor_data = []
        metric_types = ['temperature', 'humidity', 'pressure', 'light', 'motion']
        units = {'temperature': 'C', 'humidity': '%', 'pressure': 'Pa', 'light': 'lux', 'motion': 'bool'}

        # Generate data for the last 7 days
        end_time = datetime.now()
        start_time = end_time - timedelta(days=7)

        for _ in range(sensor_readings):
            device_id = random.choice(device_ids)
            metric_type = random.choice(metric_types)

            # Generate realistic values based on metric type
            if metric_type == 'temperature':
                value = random.uniform(18.0, 30.0)
            elif metric_type == 'humidity':
                value = random.uniform(30.0, 80.0)
            elif metric_type == 'pressure':
                value = random.uniform(980.0, 1020.0)
            elif metric_type == 'light':
                value = random.uniform(0.0, 1000.0)
            else:  # motion
                value = random.choice([0, 1])

            timestamp = fake.date_time_between(start_date=start_time, end_date=end_time)
            quality = random.choices(['good', 'poor', 'bad'], weights=[90, 8, 2])[0]

            sensor_data.append((
                device_id, timestamp, metric_type, value, units[metric_type], quality
            ))

        # Insert in batches for better performance
        batch_size = 1000
        for i in range(0, len(sensor_data), batch_size):
            batch = sensor_data[i:i + batch_size]
            self.cursor.executemany("""
                INSERT INTO sensor_data (sd_device_id, sd_timestamp, sd_metric_type,
                                       sd_value, sd_unit, sd_quality)
                VALUES (%s, %s, %s, %s, %s, %s)
            """, batch)
            print(f"  Inserted {min(i + batch_size, len(sensor_data))}/{len(sensor_data)} sensor readings")

        self.conn.commit()
        print(f"✓ IoT data generation completed!")

    def generate_di_data(self, batch_count=5, customers_per_batch=1000):
        """Generate DI benchmark data"""
        print(f"Generating DI data...")

        # Generate additional batch control records
        print(f"Creating {batch_count} batch control records...")
        batch_data = []
        for i in range(batch_count):
            batch_number = 1000 + i
            batch_date = fake.date_between(start_date='-30d', end_date='today')
            status = random.choices(['COMPLETED', 'RUNNING', 'FAILED'], weights=[80, 15, 5])[0]
            phase = random.choice(['EXTRACT', 'TRANSFORM', 'LOAD', 'VALIDATE'])
            records_processed = random.randint(500, 2000)
            records_rejected = random.randint(0, int(records_processed * 0.05))

            batch_data.append((
                batch_number, batch_date, status, records_processed, records_rejected, phase
            ))

        self.cursor.executemany("""
            INSERT INTO batch_control (bc_batch_number, bc_batch_date, bc_status,
                                     bc_records_processed, bc_records_rejected, bc_phase)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, batch_data)

        # Get batch IDs
        self.cursor.execute("SELECT bc_id FROM batch_control ORDER BY bc_id DESC LIMIT %s", (batch_count,))
        batch_ids = [row[0] for row in self.cursor.fetchall()]

        # Generate additional staging customer data
        print(f"Creating {customers_per_batch * len(batch_ids)} staging customer records...")
        customer_data = []

        for batch_id in batch_ids:
            for i in range(customers_per_batch):
                customer_data.append((
                    batch_id,
                    f"CUST{random.randint(100000, 999999)}",
                    f"TAX{random.randint(100000000, 999999999)}",
                    fake.first_name(),
                    fake.last_name(),
                    fake.first_name()[0] if random.random() < 0.8 else None,
                    random.choice(['M', 'F', 'O']),
                    random.randint(1, 5),
                    fake.date_of_birth(minimum_age=18, maximum_age=90),
                    fake.street_address()[:100],
                    fake.secondary_address()[:100] if random.random() < 0.3 else None,
                    fake.postcode()[:12],
                    fake.city()[:50],
                    fake.state()[:50],
                    fake.country()[:50],
                    fake.phone_number()[:20],  # Truncate to fit column
                    fake.phone_number()[:20] if random.random() < 0.4 else None,
                    fake.phone_number()[:20] if random.random() < 0.2 else None,
                    fake.email()[:100],
                    fake.email()[:100] if random.random() < 0.3 else None,
                    random.uniform(0.05, 0.25),
                    random.uniform(0.01, 0.15),
                    f"AGENT{random.randint(1000, 9999)}",
                    random.randint(300, 850),
                    random.randint(10000, 1000000),
                    fake.catch_phrase()[:100],
                    random.choice(['NEW', 'UPDATED', 'INACT']),
                    fake.date_time_this_month(),
                    random.choices(['PENDING', 'PROCESSED', 'REJECTED'], weights=[20, 75, 5])[0]
                ))

        # Insert in batches
        batch_size = 500
        for i in range(0, len(customer_data), batch_size):
            batch = customer_data[i:i + batch_size]
            self.cursor.executemany("""
                INSERT INTO staging_customer (
                    sc_batch_id, sc_customer_id, sc_tax_id, sc_first_name, sc_last_name,
                    sc_middle_initial, sc_gender, sc_tier, sc_dob, sc_address_line1,
                    sc_address_line2, sc_postal_code, sc_city, sc_state_province, sc_country,
                    sc_phone_1, sc_phone_2, sc_phone_3, sc_email_1, sc_email_2,
                    sc_national_tax_rate, sc_local_tax_rate, sc_agent_id, sc_credit_rating,
                    sc_net_worth, sc_marketing_nameplate, sc_action_type, sc_action_ts, sc_record_status
                ) VALUES (
                    %s, %s, %s, %s, %s, %s, %s, %s, %s, %s,
                    %s, %s, %s, %s, %s, %s, %s, %s, %s, %s,
                    %s, %s, %s, %s, %s, %s, %s, %s, %s
                )
            """, batch)
            print(f"  Inserted {min(i + batch_size, len(customer_data))}/{len(customer_data)} customer records")

        self.conn.commit()
        print(f"✓ DI data generation completed!")

    def close(self):
        """Close database connection"""
        if self.cursor:
            self.cursor.close()
        if self.conn:
            self.conn.close()

def main():
    parser = argparse.ArgumentParser(description='Generate IoT and DI benchmark data')
    parser.add_argument('--host', default='localhost', help='MySQL host')
    parser.add_argument('--port', type=int, default=3307, help='MySQL port')
    parser.add_argument('--database', default='benchmark_db', help='Database name')
    parser.add_argument('--user', default='benchmark_user', help='Database user')
    parser.add_argument('--password', default='benchmark_pass', help='Database password')

    # IoT parameters
    parser.add_argument('--iot-devices', type=int, default=100, help='Number of IoT devices')
    parser.add_argument('--iot-locations', type=int, default=20, help='Number of locations')
    parser.add_argument('--sensor-readings', type=int, default=10000, help='Number of sensor readings')

    # DI parameters
    parser.add_argument('--di-batches', type=int, default=5, help='Number of DI batches')
    parser.add_argument('--customers-per-batch', type=int, default=1000, help='Customers per batch')

    parser.add_argument('--skip-iot', action='store_true', help='Skip IoT data generation')
    parser.add_argument('--skip-di', action='store_true', help='Skip DI data generation')

    args = parser.parse_args()

    try:
        generator = IoTDIDataGenerator(
            host=args.host,
            port=args.port,
            database=args.database,
            user=args.user,
            password=args.password
        )

        if not args.skip_iot:
            generator.generate_iot_data(
                device_count=args.iot_devices,
                locations_count=args.iot_locations,
                sensor_readings=args.sensor_readings
            )

        if not args.skip_di:
            generator.generate_di_data(
                batch_count=args.di_batches,
                customers_per_batch=args.customers_per_batch
            )

        print("\n" + "="*60)
        print("✅ DATA GENERATION COMPLETED SUCCESSFULLY!")
        print("="*60)

    except Exception as e:
        print(f"❌ Error generating data: {e}")
        return 1
    finally:
        generator.close()

    return 0

if __name__ == "__main__":
    exit(main())