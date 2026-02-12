KEYS_PATH="/mnt/keys/controller"
PASSWORD="adminPass1234"

mkdir -p "$KEYS_PATH"

echo "Creating controller's keystore..."
keytool -genkey \
    -alias controller \
    -keyalg RSA \
    -keysize 2048 \
    -keystore "$KEYS_PATH/controller.keystore.jks" \
    -storepass "$PASSWORD" \
    -keypass "$PASSWORD" \
    -dname "CN=controller, OU=kafka, O=example, L=kafka, ST=kafka, C=kafka"

echo "Exporting controller's certificate..."
keytool -exportcert \
    -alias controller \
    -keystore "$KEYS_PATH/controller.keystore.jks" \
    -file "$KEYS_PATH/controller.cert" \
    -storepass "$PASSWORD"

echo "Creating controller's truststore..."
keytool -keystore "$KEYS_PATH/controller.truststore.jks" \
    -alias controller \
    -importcert \
    -file "$KEYS_PATH/controller.cert" \
    -storepass "$PASSWORD" \
    -noprompt
