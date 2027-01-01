# Create necessary directories
# client-keytabs dirrectory will store keytab for client
mkdir -p /mnt/keytabs/client-keytabs

# client-keytabs dirrectory will store keytab for kafka broker and controller
mkdir -p /mnt/keytabs/kafka-keytabs

KADMIN_PRINCIPAL_FULL=$KADMIN_PRINCIPAL@$REALM
KCLIENT_PRINCIPAL_FULL=$KCLIENT_PRINCIPAL@$REALM
NODES=$NODES
DNS=$DNS
NAMESPACES=$KAFKA_KUBERNETES_NAMESPACES
PRINCIPAL_PREFIX=$PRINCIPAL_PREFIX
REALM=$REALM
echo "################################################################"
echo "############### Creating keytabs for kafka node ################"
echo "################################################################"
echo "REALM                 : $REALM"
echo "KADMIN_PRINCIPAL_FULL : $KADMIN_PRINCIPAL_FULL"
echo "KCLIENT_PRINCIPAL_FULL: $KCLIENT_PRINCIPAL_FULL"
echo "KADMIN_PASSWORD       : $KADMIN_PASSWORD"
echo "NODES                 : $NODES"
echo "DNS                   : $DNS"
echo "NAMESPACES            : $NAMESPACES"
echo "PRINCIPAL_PREFIX      : $PRINCIPAL_PREFIX"
echo "REALM                 : $REALM"
echo "################################################################"

# Producer Container's User
CLIENT_KEYTAB_PATH="/mnt/keytabs/client-keytabs/client-client.keytab"
if [ ! -e "$CLIENT_KEYTAB_PATH" ]; then
    # rm "$CLIENT_KEYTAB_PATH"
    echo "Creating client keytab..."
    kadmin.local -q "ktadd -k $CLIENT_KEYTAB_PATH $KCLIENT_PRINCIPAL_FULL"
    echo "----------------------------------------------------------------"ß
else
    echo "Keytab $CLIENT_KEYTAB_PATH exist"
fi

IFS=";" read -ra knodes <<< "$NODES"

for node in "${knodes[@]}"; do
    # Create broker  keytab
    KEYTABS_FILE="/mnt/keytabs/kafka-keytabs/$node.keytab"
    PRINCIPAL="$PRINCIPAL_PREFIX/$node.$NAMESPACES.$DNS@$REALM"

    if [ ! -e "$KEYTABS_FILE" ]; then
        # rm "$BROKER_KEYTAB_PATH"
        echo "Creating $KEYTABS_FILE"
        echo "Principal $PRINCIPAL"
        kadmin.local -q "ktadd -k $KEYTABS_FILE $PRINCIPAL"
        echo "----------------------------------------------------------------"
    else
        echo "Keytab $KEYTABS_FILE exist"
    fi
done

# Set proper permissions for keytabs
chmod 777 -R /mnt/keytabs
echo "################################################################"