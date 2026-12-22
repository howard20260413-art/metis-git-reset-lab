FROM debian:stable-slim
RUN apt-get update && \
    apt-get install -y --no-install-recommends git curl ca-certificates python3 vim nano && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -m -s /bin/bash student && \
    useradd -r -s /usr/sbin/nologin gitweb

ENV LANG=C.UTF-8
COPY setup_git_server.sh /tmp/setup.sh
RUN sed -i 's/\r$//' /tmp/setup.sh && bash /tmp/setup.sh && rm /tmp/setup.sh

COPY web/server.py /opt/git-web/server.py
RUN sed -i 's/\r$//' /opt/git-web/server.py && \
    chown gitweb /opt/git-web/server.py && chmod 0400 /opt/git-web/server.py

# 網站目標會執行 CMD；Linux 主機目標用 student 登入
USER gitweb
EXPOSE 8080
CMD ["python3", "/opt/git-web/server.py"]
