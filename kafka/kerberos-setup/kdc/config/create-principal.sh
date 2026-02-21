KADMIN_PRINCIPAL_FULL=$KADMIN_PRINCIPAL@$REALM
KCLIENT_PRINCIPAL_FULL=$KCLIENT_PRINCIPAL@$REALM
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

# Create new KDC database
# kdb5_util create -s -r "${KRB5_REALM}" -P "${KRB5_ADMIN_PASSWORD}"
printf "Check for REALM & Principal \n"
if ! kadmin.local -q "list_principals" | grep "$KADMIN_PRINCIPAL"; then
    echo "Creating admin principal..."
    echo "addprinc -pw $KADMIN_PASSWORD $KADMIN_PRINCIPAL_FULL"
    kadmin.local -q "addprinc -pw $KADMIN_PASSWORD $KADMIN_PRINCIPAL_FULL"
else
    echo "$KADMIN_PRINCIPAL_FULL already exist"
fi
echo "---------------------------------------------------------------------"

if ! kadmin.local -q "list_principals" | grep "$KCLIENT_PRINCIPAL_FULL"; then
    # Producer Container's User
    echo "Creating client principal..."
    echo "addprinc -randkey $KCLIENT_PRINCIPAL_FULL"
    kadmin.local -q "addprinc -randkey $KCLIENT_PRINCIPAL_FULL"
else
    echo "$KCLIENT_PRINCIPAL_FULL already exist"
fi
echo "---------------------------------------------------------------------"

IFS=";" read -ra knodes <<< "$NODES"

for node in "${knodes[@]}"; do
    PRINCIPAL="$PRINCIPAL_PREFIX/$node.$NAMESPACES.$DNS@$REALM"
    if ! kadmin.local -q "list_principals" | grep "$PRINCIPAL"; then
        # Create broker principal
        echo "Creating $PRINCIPAL principal..."
        kadmin.local -q "addprinc -randkey $PRINCIPAL"
    else
        echo "$PRINCIPAL already exist"
    fi
    echo "---------------------------------------------------------------------"
done
