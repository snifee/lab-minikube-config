FROM debian:latest

EXPOSE 749 88 22

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get -qq update
RUN apt-get -qq install locales krb5-kdc krb5-admin-server
RUN apt-get -qq install openssh-server
RUN apt-get -qq install vim 
RUN apt-get -qq clean

COPY init-script.sh /tmp/
COPY sshd_config /etc/ssh/sshd_config
CMD /tmp/init-script.sh

