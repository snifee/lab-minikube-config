KEYS_PATH="/mnt/keys/ca"
PASSWORD="adminPass1234"
KEYS_VALIDITY_DAYS=$KEYS_VALIDITY_DAYS

echo "################################################################"
echo "############### Creating rootCA.key & rootCA.crt ##############"
echo "################################################################"

if [ ! -d "$KEYS_PATH" ]; then
 mkdir -p "$KEYS_PATH"
fi

if [[ -f "$KEYS_PATH/rootCA.key"  &&  -f "$KEYS_PATH/rootCA.crt" ]]; then
    echo "Root CA already exist in $KEYS_PATH..."
else
    echo "Generating Root CA and certificate..."
    openssl genrsa -out "$KEYS_PATH/rootCA.key" 4096
    openssl req -x509 -new -key "$KEYS_PATH/rootCA.key" -days "$KEYS_VALIDITY_DAYS" \
        -out "$KEYS_PATH/rootCA.crt" \
        -subj "/CN=KafkaRootCA/OU=Kafka/O=Example/L=City/ST=State/C=TR"\
        -passout pass:"$PASSWORD"
fi

echo "################################################################"