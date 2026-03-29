#!/bin/bash
# declare necessary variable
KRB5KDC_PATH="/mnt/lib/krb5kdc"

# Create necessary directories

echo "Creating directory $KRB5KDC_PATH..."
if [ ! -d "$KRB5KDC_PATH" ]; then
    echo "No directory exist creating directory $KRB5KDC_PATH..."
    mkdir -p "$KRB5KDC_PATH"
fi

# Function to check if KDC is running
check_kdc_running() {
    if pidof krb5kdc > /dev/null; then
        return 0
    else
        return 1
    fi
}

# Function to initialize KDC
initialize_kdc() {
    echo "Creating KDC database..."
    
    # Stop KDC services if they're running
    service krb5-kdc stop
    service krb5-admin-server stop
    
    # Remove old database files if they exist
    echo "delete $KRB5KDC_PATH/*"
    rm -rf $KRB5KDC_PATH/*
    kdb5_util create -s -r "${REALM}" -P "${KADMIN_PASSWORD}"

    if [ $? -ne 0 ]; then
        echo "Failed to create KDC database"
        exit 1
    fi

    ./create-principal.sh
    ./create-keytab.sh
}

# Check KDC database and initialize if needed
if [ ! -f "$KRB5KDC_PATH/principal" ] || [ ! -s "$KRB5KDC_PATH/principal" ]; then
    echo "No valid KDC database found. Initializing..."
    initialize_kdc
fi

# Start Kerberos services
echo "Starting Kerberos services..."
service krb5-kdc start
if [ $? -ne 0 ]; then
    echo "Failed to start krb5kdc"
    exit 1
fi

service krb5-admin-server start
if [ $? -ne 0 ]; then
    echo "Failed to start kadmind"
    exit 1
fi

echo "Verifying Kerberos services..."
if check_kdc_running; then
    echo "KDC is running successfully"
else
    echo "KDC failed to start"
    exit 1
fi

echo "Checking kadmind..."
if pidof kadmind > /dev/null; then
    echo "kadmind is running successfully"
else
    echo "kadmind failed to start"
    exit 1
fi

echo "Create keys for controller, broker & client"
./create-root-key.sh
./create-node-keys.sh


echo "Kerberos setup completed successfully"

# Keep container running and log to stdout
tail -f /var/log/krb5kdc.log /var/log/kadmin.log 2>/dev/null