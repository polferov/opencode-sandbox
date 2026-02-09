FROM debian:bookworm

RUN apt update
RUN apt upgrade -y
RUN apt install -y curl git

RUN useradd agent -m -s /bin/bash

# install node, npm, etc.
USER agent
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
RUN bash -c '\. "$HOME/.nvm/nvm.sh" && nvm install 24'

# install dotnet
RUN curl -L https://dot.net/v1/dotnet-install.sh > "$HOME/dotnet-install.sh"
RUN bash "$HOME/dotnet-install.sh" --channel 10.0
RUN echo 'export PATH="$HOME/.dotnet:$PATH"' >> ~/.bashrc

USER root
RUN apt install -y --no-install-recommends libicu-dev
USER agent

# install python
USER root
RUN apt install -y python3 python3-pip
RUN ln -s /usr/bin/python3 /usr/bin/python
USER agent

# install tools
USER root
RUN apt install -y --no-install-recommends jq
USER agent

# install opencode
RUN mkdir -p "$HOME/.config/opencode"
RUN curl -fsSL https://opencode.ai/install | bash
COPY ./opencode.json /home/agent/.config/opencode/opencode.json
RUN mkdir -p "$HOME/.local/share/opencode"
RUN mkdir -p "$HOME/.local/state/opencode"

USER root
RUN apt install -y neovim
USER agent

COPY ./entrypoint.sh /home/agent/entrypoint.sh

WORKDIR /home/agent

ENTRYPOINT [ "bash", "/home/agent/entrypoint.sh" ]