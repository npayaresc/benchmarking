# BrightAnalytics SingleStore Deployment Guide

## 📋 Prerequisites

1. **SingleStore Instance Running**
   - Cloud: Active workspace with connection credentials
   - Local: SingleStore container/server running

2. **Python Dependencies**
   ```bash
   uv add singlestoredb python-dotenv
   ```

3. **Network Access** (IMPORTANT for Cloud)
   - IP address must be whitelisted in SingleStore Cloud
   - Port 3306 must be accessible

## 🚨 Current Issue: Connection Timeout

Your connection is timing out:
```
Host: svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4-dml.aws-virginia-8.svc.singlestore.com
Port: 3306
```

### Solution: Whitelist Your IP Address

#### Option 1: SingleStore Cloud Portal (Recommended)

1. **Log in to SingleStore Cloud Portal**
   - Go to: https://portal.singlestore.com/

2. **Navigate to Your Workspace**
   - Find workspace: `svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4`

3. **Configure Firewall**
   - Click on **"Connect"** or **"Security"**
   - Find **"Allowed IP Addresses"** or **"Firewall Rules"**
   - Click **"Add IP Address"**

4. **Add Your Current IP**
   - Option A: Click **"Add My Current IP"** (automatic)
   - Option B: Manually enter your IP address

   To find your IP:
   ```bash
   curl -s https://api.ipify.org
   # Or
   curl -s https://ifconfig.me
   ```

5. **Save Changes**
   - Wait 30-60 seconds for changes to propagate

#### Option 2: Using SingleStore CLI

```bash
# Install SingleStore CLI
brew install singlestore-labs/tap/singlestore

# Login
singlestore login

# List workspaces
singlestore workspace list

# Add current IP to workspace
singlestore workspace firewall add --workspace-id <workspace-id> --auto
```

#### Option 3: Allow All IPs (Development Only - NOT RECOMMENDED for Production)

```
IP Range: 0.0.0.0/0
```

⚠️ **Security Warning:** Only use this for testing in non-production environments.

## 📝 Step-by-Step Deployment

### Step 1: Verify Configuration

Check your `.env` file:
```bash
cat .env | grep CLOUD_SINGLESTORE
```

Expected values:
```
CLOUD_SINGLESTORE_HOST=svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4-dml.aws-virginia-8.svc.singlestore.com
CLOUD_SINGLESTORE_PORT=3306
CLOUD_SINGLESTORE_USER=admin
CLOUD_SINGLESTORE_PASSWORD=<your-password>
CLOUD_SINGLESTORE_DATABASE=brana2_7bfdf39c
ENVIRONMENT=cloud
```

### Step 2: Test Connection

**IMPORTANT: Do this AFTER whitelisting your IP**

```bash
uv run python test_bright_analytics_singlestore_connection.py
```

Expected output:
```
================================================================================
🔍 TESTING CLOUD SINGLESTORE CONNECTION
================================================================================

📋 Configuration:
   Host:     svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4-dml.aws-virginia-8.svc.singlestore.com
   Port:     3306
   User:     admin
   Password: ***********************
   Database: brana2_7bfdf39c

🔌 Connecting to SingleStore... ✓

✅ Connection successful!

📊 Server Information:
   Version:     8.x.x
   Type:        SingleStore

📦 Checking database 'brana2_7bfdf39c'... ✗ NOT FOUND
   Will be created during deployment

================================================================================
✅ ALL CHECKS PASSED - READY FOR DEPLOYMENT
================================================================================
```

### Step 3: Deploy Schema

```bash
uv run python deploy_bright_analytics_to_singlestore.py
```

The script will:
1. ✅ Load configuration from `.env`
2. ✅ Connect to SingleStore Cloud
3. ✅ Create database `brana2_7bfdf39c`
4. ✅ Execute 377 DDL files in order
5. ✅ Create all tables with optimized schema
6. ✅ Verify deployment (table count, storage engines, shard keys)

Expected duration: **2-5 minutes** for 377 tables

### Step 4: Verify Deployment

The script automatically verifies, but you can also check manually:

```bash
# Connect via CLI
mysql -h svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4-dml.aws-virginia-8.svc.singlestore.com \
      -P 3306 \
      -u admin \
      -p \
      brana2_7bfdf39c
```

Then run verification queries:
```sql
-- Check table count
SELECT COUNT(*) FROM information_schema.tables
WHERE table_schema = 'brana2_7bfdf39c';
-- Expected: 377

-- Check storage engines
SELECT
    CASE WHEN create_options LIKE '%COLUMNSTORE%' THEN 'COLUMNSTORE'
         ELSE 'ROWSTORE' END AS engine,
    COUNT(*) as count
FROM information_schema.tables
WHERE table_schema = 'brana2_7bfdf39c'
GROUP BY 1;
-- Expected: 88 COLUMNSTORE, 289 ROWSTORE

-- Check shard keys
SELECT COUNT(DISTINCT table_name)
FROM information_schema.key_column_usage
WHERE table_schema = 'brana2_7bfdf39c'
  AND constraint_name LIKE '%shard%';
-- Expected: 377
```

## 🔧 Troubleshooting

### Connection Refused

```
Error: Connection refused
```

**Solutions:**
- Check if SingleStore is running
- Verify port 3306 is correct
- Check firewall rules

### Authentication Failed

```
Error: Access denied for user 'admin'
```

**Solutions:**
- Verify username in `.env`
- Check password (no extra spaces)
- Confirm user has CREATE DATABASE privileges

### Database Already Exists

```
Database 'brana2_7bfdf39c' already exists
```

**This is OK!** The script will:
- Skip database creation
- Skip existing tables
- Create only missing tables

To start fresh:
```sql
DROP DATABASE IF EXISTS brana2_7bfdf39c;
```

### Table Already Exists

```
Table 'accounts' already exists
```

**This is OK!** The script will:
- Mark as "⊘ (exists)"
- Continue to next table
- Not fail deployment

### Timeout During Deployment

**If deployment takes too long:**
1. Check network latency to cloud
2. Consider using batch mode (manual SQL execution)
3. Verify no other heavy operations running

## 📊 Deployment Output Example

```
================================================================================
🚀 SINGLESTORE SCHEMA DEPLOYMENT
================================================================================

📋 Loading configuration from .env...

📍 Environment: CLOUD
✓ Using singlestoredb native driver

🔌 Connecting to SingleStore...
✓ Connected to svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4-dml.aws-virginia-8.svc.singlestore.com:3306

📦 Creating database: brana2_7bfdf39c
✓ Database 'brana2_7bfdf39c' created

🔌 Reconnecting to database: brana2_7bfdf39c...
✓ Connected to svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4-dml.aws-virginia-8.svc.singlestore.com:3306

🔨 Deploying schema...

📝 Found 377 DDL files to execute
====================================================================================================
[  1/377] Creating account_group_structure_line... ✓
[  2/377] Creating account_groups... ✓
[  3/377] Creating accounts... ✓
...
[377/377] Creating y_translations_fr... ✓

====================================================================================================
🔍 VERIFYING DEPLOYMENT
====================================================================================================

📊 Tables Created: 377

📦 Storage Engines:
   COLUMNSTORE: 88 tables
   ROWSTORE: 289 tables

🔑 Shard Keys: 377 tables

✅ Deployment verification successful!

====================================================================================================
📈 DEPLOYMENT SUMMARY
====================================================================================================

  Database:              brana2_7bfdf39c
  Host:                  svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4-dml.aws-virginia-8.svc.singlestore.com:3306
  Files Executed:        377
  Files Failed:          0
  Tables Created:        377
  Duration:              142.53 seconds

✅ Deployment completed successfully!

====================================================================================================
🔗 CONNECTION INFORMATION
====================================================================================================

  Connect via CLI:
    mysql -h svc-0e85c7f0-e214-4dae-b050-d2c14e7290c4-dml.aws-virginia-8.svc.singlestore.com -P 3306 -u admin -p brana2_7bfdf39c

  Password: de|7VtDki2wnet276zlz{n9

====================================================================================================
```

## 🎯 Next Steps After Deployment

1. **Load Data**
   - Migrate data from MySQL
   - Use LOAD DATA for bulk imports
   - See data migration guide

2. **Test Queries**
   - Run sample queries
   - Verify performance
   - Check partition pruning

3. **Configure Application**
   - Update connection strings
   - Test application connectivity
   - Verify foreign key handling (reference-only)

4. **Monitor Performance**
   ```sql
   -- Check query performance
   SELECT * FROM information_schema.mv_query_activities
   ORDER BY start_time DESC LIMIT 20;

   -- Check table sizes
   SELECT table_name, table_rows
   FROM information_schema.tables
   WHERE table_schema = 'brana2_7bfdf39c'
   ORDER BY table_rows DESC;
   ```

## 📚 Documentation References

- **Schema Validation Report:** `VALIDATION_REPORT.md`
- **Review Summary:** `REVIEW_SUMMARY.md`
- **Query Optimization:** `QUERY_OPTIMIZATION_GUIDE.md`
- **Migration Guide:** `README.md`

## 🆘 Getting Help

If you encounter issues:

1. **Check logs:** Deployment script outputs detailed error messages
2. **Review documentation:** See files above
3. **SingleStore Support:** https://support.singlestore.com/
4. **Forums:** https://www.singlestore.com/forum/

---

## Quick Command Reference

```bash
# Test connection
uv run python test_bright_analytics_singlestore_connection.py

# Deploy schema
uv run python deploy_bright_analytics_to_singlestore.py

# Connect to database
mysql -h <host> -P 3306 -u admin -p brana2_7bfdf39c

# Check deployment status
mysql -h <host> -P 3306 -u admin -p -e "
  SELECT COUNT(*) as tables
  FROM information_schema.tables
  WHERE table_schema = 'brana2_7bfdf39c'
"
```

---

**Status:** ✅ Scripts ready for deployment
**Action Required:** Whitelist your IP address in SingleStore Cloud Portal
