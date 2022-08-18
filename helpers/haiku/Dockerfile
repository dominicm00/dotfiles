FROM docker.io/debian:latest

ENV DEBIAN_FRONTEND="noninteractive"

RUN apt update

# Base Haiku requirements
RUN apt install -y git nasm autoconf automake texinfo \
    flex bison gawk build-essential unzip wget less \
    zip zlib1g-dev libzstd-dev xorriso libtool bc attr

# GCC requirements
RUN apt install -y python3 gcc-multilib
# zlib requirements
RUN apt install -y cmake
# ICU requirements
RUN apt install -y pkg-config
# texinfo requirements
RUN apt install -y libncurses-dev

# Developer sundries
RUN apt install -y vim nano zsh bear gdb valgrind man
RUN echo "autoload -Uz compinit promptinit" > /root/.zshrc \
    && echo "compinit" >> /root/.zshrc \
    && echo "promptinit" >> /root/.zshrc \
    && echo "prompt redhat" >> /root/.zshrc \
    && echo "PROMPT='%~> '" >> /root/.zshrc

WORKDIR /src

ENTRYPOINT ["/usr/bin/zsh"]
