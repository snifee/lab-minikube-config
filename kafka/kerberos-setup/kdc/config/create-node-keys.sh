KEYS_PATH=$KEYS_PATH
PASSWORD=$KADMIN_PASSWORD
ROOT_CA_KEY_PATH="/mnt/keys/ca/rootCA.key"
ROOT_CA_CERT_PATH="/mnt/keys/ca/rootCA.crt"
DNS=$DNS
KEYSTORE_TYPE=$KEYSTORE_TYPE
VALIDITY_DAYS=$KEYS_VALIDITY_DAYS
NODES=$NODES
NAMESPACES=$KAFKA_KUBERNETES_NAMESPACES

echo "################################################################"
echo "########## creating controller truststore and keystore #########"
echo "################################################################"
echo "KEYS_PATH         =$KEYS_PATH"
echo "KADMIN_PASSWORD   =$KADMIN_PASSWORD"
echo "ROOT_CA_KEY_PATH  =$ROOT_CA_KEY_PATH"
echo "ROOT_CA_CERT_PATH =$ROOT_CA_CERT_PATH"
echo "DNS               =$DNS"
echo "KEYSTORE_TYPE     =$KEYSTORE_TYPE"
echo "VALIDITY_DAYS     =$VALIDITY_DAYS"
echo "NODES             =$NODES"
echo "NAMESPACES        =$KAFKA_KUBERNETES_NAMESPACES"
echo "################################################################"
mkdir -p "$KEYS_PATH"

IFS=";" read -ra knodes <<< "$NODES"

for node in "${knodes[@]}"; do
    NODE_KEYS_FILE="$KEYS_PATH/$node.keystore.jks"
    NODE_W_NAMESPACE="$node.$NAMESPACES"
    if [ ! -f "$NODE_KEYS_PATH" ]; then
        # 1️⃣ Generate private key + keystore
        echo "---------------------------------------------------------------------"
        echo "Creating keystore, truststore & cert for $NODE_KEYS_FILE"
        echo "---------------------------------------------------------------------"
        echo "Generate keystore for $node"
        keytool -genkeypair \
            -alias "$node" \
            -keyalg RSA \
            -keysize 2048 \
            -keystore "$NODE_KEYS_FILE" \
            -storepass "$PASSWORD" \
            -keypass "$PASSWORD" \
            -dname "CN=$NODE_W_NAMESPACE.$DNS, OU=kafka, O=Example, L=kafka, ST=kafka, C=kafka"\
            -ext "SAN=dns:$NODE_W_NAMESPACE,dns:$NODE_W_NAMESPACE.$DNS" \
            -storetype "$KEYSTORE_TYPE"
        
        # 2️⃣ Generate CSR
        echo "---------------------------------------------------------------------"
        echo "Generating CSR for $node..."
        keytool -certreq \
            -alias "$node" \
            -keystore "$NODE_KEYS_FILE"  \
            -file "$KEYS_PATH/controller.csr" \
            -storepass "$PASSWORD"

        # 3️⃣ Sign CSR with Root CA (include both DNS and FQDN)
        echo "---------------------------------------------------------------------"
        echo "Signing $node  certificate with Root CA..."
        openssl x509 -req \
            -CA "$ROOT_CA_CERT_PATH" \
            -CAkey "$ROOT_CA_KEY_PATH" \
            -in "$KEYS_PATH/controller.csr" \
            -out "$KEYS_PATH/$node-signed.crt" \
            -days "$VALIDITY_DAYS" \
            -CAcreateserial \
            -passin pass:"$PASSWORD" \
            -extensions v3_req \
            -extfile <(echo -e "[v3_req]\nsubjectAltName=DNS:*$NAMESPACES.$DNS,DNS:$NODE_W_NAMESPACE,DNS:$NODE_W_NAMESPACE.$DNS,DNS:$node")
        
        # 4️⃣ Import Root CA into keystore
        echo "---------------------------------------------------------------------"
        echo "Importing Root CA into keystore..."
        keytool -importcert \
            -alias rootCA \
            -file "$ROOT_CA_CERT_PATH" \
            -keystore "$NODE_KEYS_FILE" \
            -storepass "$PASSWORD" \
            -noprompt


        # 5️⃣ Import signed node certificate
        echo "---------------------------------------------------------------------"
        echo "Importing signed certificate..."
        keytool -importcert \
            -alias "$node" \
            -file "$KEYS_PATH/$node-signed.crt" \
            -keystore "$NODE_KEYS_FILE" \
            -storepass "$PASSWORD" \
            -noprompt

        # 6️⃣ Create truststore
        echo "---------------------------------------------------------------------"
        echo "Creating truststore for $node..."
        keytool -importcert \
            -alias rootCA \
            -file "$ROOT_CA_CERT_PATH" \
            -keystore "$KEYS_PATH/$node.truststore.jks" \
            -storepass "$PASSWORD" \
            -noprompt \
            -storetype "$KEYSTORE_TYPE"
    else
        echo "Controller keystore found in $KEYS_PATH"
    fi
done

echo "---------------------------------------------------------------------"
echo "Creating client truststore and PEM"
if [ ! -f "$KEYS_PATH/client.truststore.jks" ]; then
    echo "Creating client.truststore.jks..."
    keytool -importcert \
        -alias rootCA \
        -file "$ROOT_CA_CERT_PATH" \
        -keystore "$KEYS_PATH/client.truststore.jks" \
        -storepass "$PASSWORD" \
        -noprompt \
        -storetype "$KEYSTORE_TYPE"
fi
echo "################################################################"

