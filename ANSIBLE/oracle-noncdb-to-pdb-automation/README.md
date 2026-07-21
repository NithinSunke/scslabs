# Oracle NON-CDB to PDB Automation

Automated Ansible playbooks for seamless conversion of Oracle Non-Container Databases (NON-CDB) to Pluggable Databases (PDB) using the DBMS_PDB plug-in method. Includes GitLab CI/CD integration for reliable, repeatable database migrations with automated rollback capabilities.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Directory Structure](#directory-structure)
- [Installation & Setup](#installation--setup)
- [Configuration](#configuration)
- [Usage](#usage)
- [Playbooks](#playbooks)
- [Roles](#roles)
- [SQL Scripts](#sql-scripts)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)

## Overview

This automation solution streamlines the migration of Oracle NON-CDB databases to PDB format, which is a mandatory requirement for Oracle 23c. The solution orchestrates multiple validation, backup, and conversion steps with comprehensive error handling and automated rollback on failure.

**Supported Versions:** Oracle 19c and later

## Features

✅ **Pre-Migration Validation**
- Host and database readiness checks
- Compatibility validation before migration
- Pre-conversion database state verification

✅ **Automated Backup & Recovery**
- RMAN backup generation
- Automated rollback on failure
- Backup integrity verification

✅ **Intelligent Conversion**
- XML metadata generation via DBMS_PDB.DESCRIBE
- Compatibility checks
- PDB creation with proper file mapping
- NON-CDB to PDB conversion execution

✅ **Post-Migration Validation**
- PDB status verification
- Data integrity checks
- Comprehensive conversion reports

✅ **CI/CD Integration**
- GitLab CI pipeline ready
- Automated execution with variable injection
- Detailed logging and audit trails

## Prerequisites

### Infrastructure Requirements
- **Source Host:** Oracle NON-CDB database server (Oracle 19c+)
- **Target Host:** Oracle Container Database (CDB) server for PDB creation
- **Network:** SSH connectivity between automation host and both database servers
- **Storage:** NFS mount points for XML metadata and RMAN backups
- **User:** Oracle OS user with proper `SUDO` permissions

### Software Requirements
- **Ansible:** 2.9 or later
- **Python:** 3.6 or later
- **SQL*Plus:** Installed on database servers
- **RMAN:** Configured with network connectivity
- **NFS:** Mounted and accessible on both hosts

### Database Requirements
- **Source DB:** Healthy NON-CDB in `OPEN` state
- **Target CDB:** Running with sufficient tablespace
- **Oracle Home:** Identical or compatible versions on both systems
- **Character Set:** Compatible character set between source and target

## Directory Structure

```
oracle-noncdb-to-pdb-automation/
├── README.md                          # This file
├── ansible/
│   ├── inventory/                     # Ansible inventory files
│   │   └── prod.yml                   # Production environment hosts
│   ├── group_vars/
│   │   └── all.yml                    # Global variables for all hosts
│   ├── playbooks/                     # Main playbooks
│   │   ├── prepare_host.yml           # Host readiness checks
│   │   ├── backup.yml                 # RMAN backup execution
│   │   ├── convert.yml                # NON-CDB to PDB conversion
│   │   ├── finalize.yml               # Post-conversion steps
│   │   ├── validate.yml               # Validation and reporting
│   │   └── rollback.yml               # Rollback procedures
│   ├── roles/                         # Ansible roles
│   │   ├── oracle_env/                # Oracle environment setup
│   │   ├── backup/                    # RMAN backup operations
│   │   ├── sqlplus/                   # SQL execution tasks
│   │   ├── rollback/                  # Rollback logic
│   │   └── validation/                # Validation checks
│   └── templates/                     # Jinja2 templates
├── sql/                               # SQL scripts
│   ├── precheck.sql                   # Database readiness verification
│   ├── compatibility.sql              # Compatibility checks
│   ├── describe.sql                   # Generate XML metadata
│   ├── create_pdb.sql                 # PDB creation script
│   ├── noncdb_to_pdb.sql              # Conversion execution
│   └── post_validation.sql            # Post-migration validation
├── shell/                             # Shell scripts
│   ├── backup.sh                      # RMAN backup wrapper
│   └── rollback.sh                    # Recovery procedures
├── docs/                              # Additional documentation
└── gitlab-ci/                         # GitLab CI configuration
```

## Installation & Setup

### 1. Clone Repository

```bash
git clone https://gitlab.com/your-org/oracle-noncdb-to-pdb-automation.git
cd oracle-noncdb-to-pdb-automation
```

### 2. Install Ansible

```bash
# Using pip
pip install ansible>=2.9

# Or using package manager (Ubuntu/Debian)
sudo apt-get install ansible

# Or using package manager (RHEL/CentOS)
sudo yum install ansible
```

### 3. Configure SSH Access

Ensure passwordless SSH is configured from the Ansible control node to all target hosts:

```bash
# Generate SSH key (if not exists)
ssh-keygen -t rsa -b 4096

# Copy public key to target hosts
ssh-copy-id oracle@source-db-host
ssh-copy-id oracle@target-cdb-host
```

### 4. Update Inventory

Edit [ansible/inventory/prod.yml](ansible/inventory/prod.yml) with your environment details:

```yaml
oracle_hosts:
  hosts:
    source-db:
      ansible_host: 192.168.1.10
      ansible_user: oracle
    target-cdb:
      ansible_host: 192.168.1.11
      ansible_user: oracle
```

## Configuration

### Global Variables

Edit [ansible/group_vars/all.yml](ansible/group_vars/all.yml) to customize your migration:

```yaml
# Oracle Paths
oracle_home: /u01/app/oracle/product/19.0.0/dbhome_1
SOURCE_ORACLE_SID: NCDB           # Source non-CDB name
TARGET_CDB_SID: CDB1              # Target container database name
PDB_NAME: NCDB1                   # New PDB name

# Storage Paths
xml_dir: /mnt/nfs/oracle/pdbxml   # XML metadata location
nfs_backup_root: /mnt/nfs/backups/oracle  # RMAN backup location

# Conversion Parameters
FILE_NAME_CONVERT: '+DATA/NCDB/datafile/,+DATA/CDB1/NCDB1/datafile/'
```

### GitLab CI Variables

If using GitLab CI, set these CI/CD variables in your project:

| Variable | Description | Example |
|----------|-------------|---------|
| `TARGET_DB` | Target CDB hostname | `prod-cdb-01` |
| `SOURCE_DB` | Source NON-CDB hostname | `prod-ncdb-01` |
| `PDB_NAME` | New PDB name | `NCDB1` |
| `SOURCE_ORACLE_HOME` | Source Oracle home | `/u01/app/oracle/product/19.0.0/dbhome_1` |
| `SOURCE_ORACLE_SID` | Source database SID | `NCDB` |
| `XML_DIR` | XML metadata directory | `/mnt/nfs/oracle/pdbxml` |
| `BACKUP_DIR` | RMAN backup directory | `/mnt/nfs/backups/oracle` |
| `FILE_NAME_CONVERT` | ASM file mapping | `+DATA/NCDB/,...` |
| `SSH_PRIVATE_KEY` | SSH private key for authentication | `[base64 encoded key]` |

## Usage

### Run Full Migration

```bash
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/prepare_host.yml
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/backup.yml
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/convert.yml
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/finalize.yml
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/validate.yml
```

### Run Individual Playbooks

```bash
# Pre-migration checks only
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/prepare_host.yml

# Perform backup
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/backup.yml

# Execute conversion
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/convert.yml

# Validate results
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/validate.yml

# Rollback on failure
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/rollback.yml
```

### With Custom Variables

```bash
ansible-playbook -i ansible/inventory/prod.yml \
  -e "SOURCE_ORACLE_SID=MYDB PDB_NAME=MYPDB" \
  ansible/playbooks/convert.yml
```

## Playbooks

### 1. prepare_host.yml
Validates host and database readiness before migration.

**Tasks:**
- Verify Oracle home exists
- Check database connectivity
- Validate log directory permissions
- Execute pre-check SQL script

**Runs on:** Both source and target hosts

---

### 2. backup.yml
Performs RMAN backup of the source non-CDB.

**Tasks:**
- Execute RMAN backup script
- Verify backup completion
- Generate backup manifest
- Check backup integrity

**Runs on:** Source host

---

### 3. convert.yml
Executes the NON-CDB to PDB conversion process.

**Tasks:**
- Generate XML metadata (DBMS_PDB.DESCRIBE)
- Run compatibility checks
- Create PDB from NON-CDB
- Execute noncdb_to_pdb.sql
- Configure PDB parameters

**Runs on:** Target host

---

### 4. finalize.yml
Completes post-migration configuration.

**Tasks:**
- Register PDB in listener
- Open PDB
- Configure archive logging
- Apply patches if needed

**Runs on:** Target host

---

### 5. validate.yml
Validates the converted PDB and generates reports.

**Tasks:**
- Verify PDB status
- Compare data checksums
- Validate data dictionaries
- Generate detailed report
- Archive logs

**Runs on:** Target host

---

### 6. rollback.yml
Rolls back to previous state on failure.

**Tasks:**
- Stop PDB creation
- Restore from backup
- Recover source database
- Generate rollback report

**Runs on:** Target host

## Roles

### oracle_env
Sets up and validates Oracle environment variables.

**Variables:**
- `oracle_home` - Oracle installation directory
- `SOURCE_ORACLE_SID` - Source database identifier

---

### backup
Manages RMAN backup operations.

**Key Tasks:**
- Initiate full database backup
- Log backup output
- Verify backup completion

---

### sqlplus
Executes SQL scripts against Oracle databases.

**Features:**
- Dynamic script execution
- Output capture and logging
- Error handling

---

### validation
Performs comprehensive migration validation.

**Checks:**
- PDB open status
- Tablespace availability
- User and privilege verification
- Data integrity

---

### rollback
Manages rollback procedures on failure.

**Features:**
- Automatic failure detection
- Backup restoration
- Database recovery
- Audit logging

## SQL Scripts

### precheck.sql
Pre-migration database validation.

**Checks:**
- Database open mode
- Compatibility mode
- Character set
- Redo log configuration

---

### compatibility.sql
Compatibility assessment for conversion.

**Validates:**
- Feature usage
- Deprecated parameters
- Storage configurations
- PDB restrictions

---

### describe.sql
Generates XML metadata of NON-CDB structure.

**Output:**
- XML file with database structure
- Datafile mapping information
- Control file specifications

---

### create_pdb.sql
Creates PDB from NON-CDB metadata.

**Actions:**
- Creates PDB with XML template
- Configures file locations
- Sets initialization parameters

---

### noncdb_to_pdb.sql
Executes actual NON-CDB to PDB conversion.

**Operations:**
- Updates internal data structures
- Reconfigures dictionary
- Applies PDB-specific settings

---

### post_validation.sql
Post-migration verification script.

**Validates:**
- All objects present
- No invalid objects
- Constraints intact
- Performance statistics current

## Troubleshooting

### SSH Connection Issues

```bash
# Test SSH connectivity
ssh -v oracle@target-host

# Verify SSH key permissions
ls -la ~/.ssh
chmod 600 ~/.ssh/id_rsa
chmod 644 ~/.ssh/id_rsa.pub

# Check authorized_keys on remote
ssh oracle@target-host "cat ~/.ssh/authorized_keys"
```

### Ansible Inventory Problems

```bash
# Verify inventory syntax
ansible-inventory -i ansible/inventory/prod.yml --list

# Test host connectivity
ansible all -i ansible/inventory/prod.yml -m ping
```

### Oracle Connectivity Issues

```bash
# Test SQLPlus connection
sqlplus -v

# Verify Oracle environment
echo $ORACLE_HOME
echo $ORACLE_SID

# Check listener status
lsnrctl status
```

### Storage/NFS Issues

```bash
# Verify NFS mounts
mount | grep nfs

# Check directory permissions
ls -ld /mnt/nfs/oracle/pdbxml
ls -ld /mnt/nfs/backups/oracle

# Verify free space
df -h /mnt/nfs/
```

### Rollback After Failed Conversion

```bash
# If conversion fails, run rollback
ansible-playbook -i ansible/inventory/prod.yml ansible/playbooks/rollback.yml

# Check rollback logs
tail -f /var/log/oracle-pdb-conversion/rollback.log
```

### View Execution Logs

```bash
# On target host
tail -f /var/log/oracle-pdb-conversion/convert.log
tail -f /var/log/oracle-pdb-conversion/validate.log

# Ansible verbose output
ansible-playbook -i ansible/inventory/prod.yml \
  -vvv \
  ansible/playbooks/convert.yml
```

## Important Notes

⚠️ **Before Running:**
- Test in a non-production environment first
- Ensure complete database backups exist
- Have rollback procedures tested and ready
- Verify SSH connectivity to all target hosts
- Confirm adequate storage for backups and temporary files

⚠️ **Configuration Required:**
- Replace inventory IPs with actual hostnames/IPs
- Update Oracle paths for your environment
- Configure proper RMAN restore logic in [shell/rollback.sh](shell/rollback.sh)
- Ensure the Ansible runner can reach all hosts over SSH
- Verify NFS accessibility from both source and target hosts

⚠️ **Post-Migration:**
- Update connection strings in applications
- Reconfigure RMAN backups for new PDB
- Update monitoring and alerting
- Test all application functionality

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Test changes in a development environment
2. Document any new variables or parameters
3. Update this README for new features
4. Follow Ansible best practices
5. Add error handling and logging

## License

[Add your license information here]

## Support

For issues, questions, or suggestions:
- Create an issue in the repository
- Contact the database administration team
- Refer to Oracle documentation: [NON-CDB to PDB Conversion](https://docs.oracle.com/en/database/oracle/oracle-database/19/upgrade/converting-a-non-cdb-to-a-pdb.html)
