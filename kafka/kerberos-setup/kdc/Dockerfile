FROM debian:latest

EXPOSE 749 88/udp

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get -qq update
RUN apt-get -qq install locales krb5-kdc krb5-admin-server
RUN apt-get -qq install vim 
RUN apt-get -qq clean

COPY init-script.sh /tmp/
ENTRYPOINT [ "/tmp/init-script.sh" ] 
