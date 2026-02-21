FROM debian:latest

EXPOSE 749 88/udp

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get -qq update
RUN apt-get -qq install locales krb5-kdc krb5-admin-server
RUN apt-get -qq install vim 
RUN apt-get -qq clean
RUN apt-get -qq install default-jdk

# Create necessary directories
RUN mkdir -p /etc/krb5kdc 
RUN mkdir -p /var/log/kerberos
# Create log files
RUN touch /var/log/krb5kdc.log /var/log/kadmin.log
RUN chmod 644 /var/log/krb5kdc.log /var/log/kadmin.log

# Copy configuration files
COPY config/krb5.conf /etc/krb5.conf
COPY config/kdc.conf /etc/krb5kdc/kdc.conf
COPY config/kadm5.acl /etc/krb5kdc/kadm5.acl


COPY config/starter-kerberos.sh /starter-kerberos.sh
COPY config/create-node-keys.sh /create-node-keys.sh
COPY config/create-keytab.sh /create-keytab.sh
COPY config/create-root-key.sh /create-root-key.sh
COPY config/create-principal.sh /create-principal.sh


RUN chmod +x /starter-kerberos.sh
RUN chmod +x /create-node-keys.sh
RUN chmod +x /create-keytab.sh
RUN chmod +x /create-root-key.sh
RUN chmod +x /create-principal.sh


ENTRYPOINT [ "/starter-kerberos.sh" ] 
# CMD ["/bin/bash"]
