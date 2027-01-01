FROM confluentinc/cp-kafka:latest

USER root

COPY config/starter-broker.sh /starter-broker.sh
COPY config/broker-jaas.conf /opt/kafka/config/kraft/broker-jaas.conf
COPY config/krb5.conf /etc/krb5.conf
COPY config/kafka-broker.keytab /opt/kafka/config/kraft/keytabs/kafka-broker.keytab

RUN mkdir -p /opt/kafka/config/kraft/keys
RUN chmod 777 -R /opt/kafka/config/kraft
RUN chmod 777 -R /opt/kafka/config/kraft/keys

RUN chmod +x /starter-broker.sh

ENTRYPOINT [ "/starter-broker.sh"]