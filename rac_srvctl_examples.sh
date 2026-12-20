#!/usr/bin/env bash
# Common srvctl commands for an Oracle RAC database (12c and later syntax).
# This is a reference, not a script to run top to bottom. Copy the line you need.
# Replace racdb, racdb1 and node names with your own. Run as the Oracle software owner.

DB=racdb

# Status of the database and each instance
srvctl status database -db "$DB" -verbose

# Configuration (instances, nodes, spfile, services)
srvctl config database -db "$DB"

# Start the whole database (Clusterware decides placement)
srvctl start database -db "$DB"

# Start the database in a given state: open, mount or nomount
srvctl start database -db "$DB" -startoption mount

# Start or stop one instance on a specific node
srvctl start instance -db "$DB" -node node1
srvctl stop instance -db "$DB" -node node1 -stopoption immediate

# Stop the whole database
srvctl stop database -db "$DB" -stopoption immediate

# Services
srvctl status service -db "$DB"
