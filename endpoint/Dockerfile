FROM python:3.14-slim


ENV TERM=xterm \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8
WORKDIR /app

RUN apt-get update && apt-get install -y curl nano iproute2 git cron \
    && rm -rf /var/lib/apt/lists/*
# Clone endpoint-folder
RUN git init
RUN git remote add origin https://github.com/dchristl/macless-haystack.git
RUN git config core.sparseCheckout true
RUN echo "endpoint" >> .git/info/sparse-checkout
RUN git pull origin main
RUN git checkout main
# Configure python
RUN pip install --upgrade pip
RUN pip install --no-cache-dir -r endpoint/requirements.txt
# Update server files on startup
CMD ["sh", "-c", "./endpoint/updateRepo && exec python -u endpoint/mh_endpoint.py"]