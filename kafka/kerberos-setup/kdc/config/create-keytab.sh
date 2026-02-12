# Create necessary directories
mkdir -p /var/lib/krb5kdc
mkdir -p /etc/krb5kdc
mkdir -p /mnt/keytabs/client-keytabs
mkdir -p /mnt/keytabs/kafka-keytabs

KADMIN_PRINCIPAL_FULL=$KADMIN_PRINCIPAL@$REALM
KCLIENT_PRINCIPAL_FULL=$KCLIENT_PRINCIPAL@$REALM
KBROKER_PRINCIPAL_FULL=$KBROKER_PRINCIPAL@$REALM
KCONTROLLER_PRINCIPAL_FULL=$KCONTROLLER_PRINCIPAL@$REALM

echo "REALM: $REALM"
echo "KADMIN_PRINCIPAL_FULL: $KADMIN_PRINCIPAL_FULL"
echo "KADMIN_PASSWORD: $KADMIN_PASSWORD"
echo "KCONTROLLER_PRINCIPAL_FULL: $KCONTROLLER_PRINCIPAL_FULL"
echo "KBROKER_PRINCIPAL_FULL: $KBROKER_PRINCIPAL_FULL"

# Producer Container's User
echo "Creating broker keytab..."
echo "ktadd -k /mnt/keytabs/client-keytabs/client-client.keytab $KCLIENT_PRINCIPAL_FULL"
kadmin.local -q "ktadd -k /mnt/keytabs/client-keytabs/client-client.keytab $KCLIENT_PRINCIPAL_FULL"
# Create broker  keytab
echo "Creating broker  keytab..."
echo "ktadd -k /mnt/keytabs/kafka-keytabs/kafka-broker.keytab $KBROKER_PRINCIPAL_FULL"
kadmin.local -q "ktadd -k /mnt/keytabs/kafka-keytabs/kafka-broker.keytab $KBROKER_PRINCIPAL_FULL"

# Create controller  keytab
echo "Creating controller  keytab..."
echo "ktadd -k /mnt/keytabs/kafka-keytabs/kafka-controller.keytab $KCONTROLLER_PRINCIPAL_FULL"
kadmin.local -q "ktadd -k /mnt/keytabs/kafka-keytabs/kafka-controller.keytab $KCONTROLLER_PRINCIPAL_FULL"

# Set proper permissions for keytabs
chmod 777 -R /mnt/keytabs