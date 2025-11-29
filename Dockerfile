# Base image
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# 1. Installation des paquets de base (y compris sudo, docker‑cli…)
RUN apt-get update && \
    apt-get install -y \
      curl \
      unzip \
      sudo \
      locales \
      python3 \
      python3-pip \
      ca-certificates \
      gnupg \
      lsb-release && \
    locale-gen en_US.UTF-8 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 2. Installation de Node.js (LTS 18)
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 3. Installation de la CLI Docker
RUN install -m 0755 -d /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
      | gpg --dearmor -o /etc/apt/keyrings/docker.gpg && \
    chmod a+r /etc/apt/keyrings/docker.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
      https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
      | tee /etc/apt/sources.list.d/docker.list > /dev/null && \
    apt-get update && \
    apt-get install -y docker-ce-cli && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 4. (Optionnel) installation de code-server ou autre outil
RUN curl -fsSL https://code-server.dev/install.sh | sh

# 5. Création d’un utilisateur non-root + sudo
RUN useradd -m coder && \
    # Optionnel : créer le groupe docker (si besoin) et y ajouter coder
    groupadd -f docker && usermod -aG docker coder && \
    # Donner les droits sudo sans mot de passe
    echo "coder ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# 6. Définir l’utilisateur “par défaut” à coder
USER coder
WORKDIR /home/coder

# 7. (Optionnel) Exposer un port, définir CMD/ENTRYPOINT
EXPOSE 8080
CMD ["bash"]
