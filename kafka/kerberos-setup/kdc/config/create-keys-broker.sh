KEYS_PATH="/mnt/keys/broker"
PASSWORD="adminPass1234"

echo $KEYS_PATH
echo $PASSWORD

mkdir -p "$KEYS_PATH"

echo "Creating broker's keystore..."
keytool -genkey \
    -alias broker \
    -keyalg RSA \
    -keysize 2048 \
    -keystore "$KEYS_PATH/broker.keystore.jks" \
    -storepass "$PASSWORD" \
    -keypass "$PASSWORD" \
    -dname "CN=broker, OU=kafka, O=example, L=kafka, ST=kafka, C=kafka" \
    -storetype PKCS12

echo "Exporting broker's certificate..."
keytool -exportcert \
    -alias broker \
    -keystore "$KEYS_PATH/broker.keystore.jks" \
    -file "$KEYS_PATH/broker.cert" \
    -storepass "$PASSWORD" \
    -rfc

echo "Creating broker's truststore..."
keytool -importcert \
    -alias broker \
    -file "$KEYS_PATH/broker.cert" \
    -keystore "$KEYS_PATH/broker.truststore.jks" \
    -storepass "$PASSWORD" \
    -noprompt \
    -storetype PKCS12

echo "Exporting client's truststore..."
keytool -importcert \
    -alias broker \
    -file "$KEYS_PATH/broker.cert" \
    -keystore "$KEYS_PATH/client.truststore.jks" \
    -storepass "$PASSWORD" \
    -noprompt \
    -storetype PKCS12

echo "Exporting client's CA certificate..."
keytool -exportcert \
    -alias broker \
    -keystore "$KEYS_PATH/broker.truststore.jks" \
    -file "$KEYS_PATH/client.pem" \
    -rfc \
    -storepass "$PASSWORD" \
    -storetype PKCS12