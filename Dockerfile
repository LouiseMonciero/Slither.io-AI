FROM ubuntu:22.04

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get clean && apt-get install -y \
    x11vnc \
    xvfb \
    fluxbox \
    wmctrl \
    wget \
    gnupg \
    gnupg2 \
    ca-certificates \
    curl \
    tigervnc-standalone-server \
    tigervnc-common

# Install browser based on architecture
# - amd64: Google Chrome (original behavior)
# - arm64: Chromium (compatible alternative)
RUN ARCH=$(dpkg --print-architecture) && \
    if [ "$ARCH" = "amd64" ]; then \
        wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /usr/share/keyrings/google-chrome-keyring.gpg && \
        echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome-keyring.gpg] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list && \
        apt-get update && apt-get install -y google-chrome-stable && \
        CHROME_VERSION=$(google-chrome --version | awk '{print $3}' | cut -d '.' -f 1) && \
        wget -O /tmp/chromedriver.zip "https://storage.googleapis.com/chrome-for-testing-public/$(wget -qO- https://googlechromelabs.github.io/chrome-for-testing/LATEST_RELEASE_${CHROME_VERSION})/linux64/chromedriver-linux64.zip" && \
        unzip /tmp/chromedriver.zip -d /tmp/ && \
        mv /tmp/chromedriver-linux64/chromedriver /usr/local/bin/ && \
        chmod +x /usr/local/bin/chromedriver && \
        rm -rf /tmp/chromedriver*; \
    else \
        apt-get update && apt-get install -y chromium-browser chromium-chromedriver && \
        ln -sf /usr/bin/chromium-browser /usr/bin/google-chrome && \
        ln -sf /usr/bin/chromedriver /usr/local/bin/chromedriver; \
    fi

# Install Python and tools
RUN apt-get update && apt-get install -y \
    python3 \
    python3-setuptools \
    python3-pip \
    unzip

# Install Python Selenium
RUN pip3 install selenium

# Create apps user and directories
RUN useradd -m apps \
    && mkdir -p /home/apps \
    && chown -v -R apps:apps /home/apps \
    && chmod 777 /home/apps

# Note: DISPLAY is set at runtime, not build time
#RUN export DISPLAY=:0

# Copy application files
#COPY bootstrap.sh /
#RUN chmod 777 /bootstrap.sh
COPY . /home/apps
RUN chmod 777 /home/apps

WORKDIR /home/apps

#CMD '/bootstrap.sh'
