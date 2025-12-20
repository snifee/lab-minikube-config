FROM confluentinc/cp-kafka:latest

RUN apt-get update && \
    apt-get install -y \
    wget \
    vim \
    telnet \
    krb5-user \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* && \
    mkdir /var/run/sshd

COPY starter-controller.sh /opt/kafka/bin

ENTRYPOINT [ "./opt/kafka/bin/starter-controller.sh" ]