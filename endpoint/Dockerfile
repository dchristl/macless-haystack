FROM python:3.14-slim


ENV TERM=xterm \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8
WORKDIR /app

RUN apt-get update && apt-get install -y curl nano iproute2 git cron p7zip-full cpio \
    && rm -rf /var/lib/apt/lists/*
# Clone endpoint-folder
RUN git init
RUN git remote add origin https://github.com/dchristl/macless-haystack.git
RUN git config core.sparseCheckout true
RUN echo "endpoint" >> .git/info/sparse-checkout
ARG SOURCE_VERSION
RUN echo "Building source revision ${SOURCE_VERSION}" && git pull origin main
RUN git checkout main
# Configure python
RUN pip install --upgrade pip
RUN pip install --no-cache-dir -r endpoint/requirements.txt
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD cd /app/endpoint && python -c "import mh_config, urllib.request; urllib.request.urlopen('http://127.0.0.1:' + str(mh_config.getPort()) + '/health', timeout=5)"
# Update server files on startup
CMD ["sh", "-c", "./endpoint/updateRepo && ./endpoint/install_coreadi && exec python -u endpoint/mh_endpoint.py"]