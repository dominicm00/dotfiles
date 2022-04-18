FROM docker.io/debian:bullseye-slim

ENV DEBIAN_FRONTEND="noninteractive"

RUN apt-get update

# Base Haiku requirements
RUN apt-get install -y git nasm autoconf automake texinfo less 
RUN apt-get install -y flex bison gawk build-essential unzip wget
RUN apt-get install -y zip zlib1g-dev libzstd-dev xorriso libtool bc

# GCC requirements
RUN apt-get install -y python3 gcc-multilib
# zlib requirements
RUN apt-get install -y cmake
# ICU requirements
RUN apt-get install -y pkg-config
# texinfo requirements
RUN apt-get install -y libncurses-dev

# Developer sundries
RUN apt-get install -y vim nano zsh bear
RUN echo "autoload -Uz compinit promptinit" > /root/.zshrc \
    && echo "compinit" >> /root/.zshrc \
    && echo "promptinit" >> /root/.zshrc \
    && echo "prompt redhat" >> /root/.zshrc \
    && echo "PROMPT='%~> '" >> /root/.zshrc

WORKDIR /src

ENTRYPOINT ["/usr/bin/zsh"]
