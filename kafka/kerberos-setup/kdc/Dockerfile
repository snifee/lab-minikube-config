FROM debian:latest

EXPOSE 749 88/udp

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get -qq update
RUN apt-get -qq install locales krb5-kdc krb5-admin-server
RUN apt-get -qq install vim 
RUN apt-get -qq clean
RUN apt-get -qq install default-jdk

    # Create necessary directories
RUN mkdir -p /var/lib/krb5kdc \
    && mkdir -p /etc/krb5kdc \
    && mkdir -p /var/log/kerberos

COPY config/starter-kerberos.sh /starter-kerberos.sh
COPY config/create-keys-controller.sh /create-keys-controller.sh
COPY config/create-keys-broker.sh /create-keys-broker.sh
COPY config/create-keytab.sh /create-keytab.sh

# Copy configuration files
COPY config/krb5.conf /etc/krb5.conf
COPY config/kdc.conf /etc/krb5kdc/kdc.conf
COPY config/kadm5.acl /etc/krb5kdc/kadm5.acl

RUN chmod +x /starter-kerberos.sh
RUN chmod +x /create-keys-controller.sh
RUN chmod +x /create-keys-broker.sh
RUN chmod +x /create-keytab.sh

# Create log files
RUN touch /var/log/krb5kdc.log /var/log/kadmin.log \
    && chmod 644 /var/log/krb5kdc.log /var/log/kadmin.log

ENTRYPOINT [ "/starter-kerberos.sh" ] 

# CMD ["/bin/bash"]
