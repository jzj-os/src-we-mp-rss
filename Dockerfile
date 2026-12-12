# 请别再加前端编译了，前端编译非常占用工作流时间 ,可以 编译后复制到static目录再提交pull request
FROM --platform=$BUILDPLATFORM ghcr.io/rachelos/base-full:latest AS runtime

ENV PIP_INDEX_URL=https://pypi.tuna.tsinghua.edu.cn/simple
ENV INSTALL=True
ENV BROWSER_TYPE=webkit
ENV PLANT_PATH=/app/env
ENV WEREAD_LIC_PATH=/app/data/wx.lic
ENV WEREAD_PROFILE_DIR=/app/data/weread-chrome-profile
ENV PLAYWRIGHT_BROWSERS_PATH=/app/env/driver/_x86_64
# 国内网络：apt 走清华源，playwright 浏览器下载走 npmmirror（上游 base-full 是 Ubuntu jammy）
RUN sed -i 's|http://archive.ubuntu.com/ubuntu/|https://mirrors.tuna.tsinghua.edu.cn/ubuntu/|g; s|http://security.ubuntu.com/ubuntu/|https://mirrors.tuna.tsinghua.edu.cn/ubuntu/|g; s|http://archive.ubuntu.com/ubuntu|https://mirrors.tuna.tsinghua.edu.cn/ubuntu|g; s|http://security.ubuntu.com/ubuntu|https://mirrors.tuna.tsinghua.edu.cn/ubuntu|g' /etc/apt/sources.list
ENV PLAYWRIGHT_DOWNLOAD_HOST=https://npmmirror.com/mirrors/playwright

WORKDIR /app
RUN echo "1.0.$(date +%Y%m%d.%H%M)">>docker_version.txt
COPY requirements.txt install.sh ./
RUN apt-get update && apt-get install -y --no-install-recommends bash && rm -rf /var/lib/apt/lists/* \
    && chmod +x /app/install.sh && /app/install.sh

COPY . .
COPY config.example.yaml /app/config.yaml
# 微信读书 Cookie 自动刷新：安装 Chromium 浏览器（与 webkit 共存）
RUN VENV=$(ls -d /app/env_* | head -1) && \
    PLAYWRIGHT_BROWSERS_PATH=/app/env/driver/_$(uname -m) "$VENV/bin/python3" -m playwright install chromium && \
    "$VENV/bin/python3" -m playwright install-deps chromium || true
RUN chmod +x /app/start.sh

EXPOSE 8001
CMD ["/app/start.sh"]
