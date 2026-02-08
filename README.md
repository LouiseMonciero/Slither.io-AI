# slither.io-v0

`slither.io-v0` is an openAI [gym](https://gym.openai.com/) enviroment for testing and evaluating reinforcment learning algorithms in a popular classic snake game such as [slither.io](http://slither.io/). The enviroment has a reasonably large field with multiple snakes. snakes grow when eating randomly-appearing fruit a snake dies when colliding with another snake, itself, or the wall and the game ends when all snakes die.   

Getting started
===============

Installation
------------

<h3>Supported systems:</h3>

| Platform | Architecture | Status |
|----------|--------------|--------|
| Linux | amd64 (Intel/AMD) |  Fully supported |
| Linux | arm64 |  Fully supported |
| macOS | Intel |  Fully supported |
| macOS | Apple Silicon (M1/M2/M3) |  Fully supported |

**Python versions:** Python 3.8+ recommended (Python 2.7 and 3.5 are deprecated)

To get started, first install ``slither.io-v0``:

~~~~~~~~~~~~~~~~~
    git clone https://github.com/BabakAkbari/Slither.io-AI.git
    cd Slither.io-AI/
    pip install -e gym-slitherio				
~~~~~~~~~~~~~~~~~~

Now install the latest version of [docker](https://docs.docker.com/install/) and then:

~~~~~~~~~~~~~~~~~~
docker build -t slitherio .
docker run --name=slither -v $(pwd):/home/apps -p 5005:5005 -p 5900:5900 -it --rm --user apps --privileged slitherio bash -l
~~~~~~~~~~~~~~~~~~

In the docker container's bash run the following commands:

~~~~~~~~~~~~~~~~~~
export DISPLAY=:0
vncserver :0
cd /home/apps
python3 remote.py
~~~~~~~~~~~~~~~~~~


You will be asked to setup a password for your vnc enviroment. By default the password `secure` is hardcoded. You can change it whenever you want.
Now your vncserver is ready and you can use any vncclient software with the given password to view the following screen.  
<img src="http://s6.picofile.com/file/8389207684/Screenshot_from_2020_02_24_22_33_30.png">

---

## Changelog

### 2026-02-08 - Docker Modernization & Multi-Architecture Support

**What was fixed:**

1. **Deprecated `apt-key` method** - The original Dockerfile used `apt-key add` which is deprecated in modern Ubuntu. Updated to use the modern GPG keyring approach.

2. **Bintray shutdown** - The TigerVNC download source (bintray.com) has been permanently shut down. Replaced with Ubuntu's packaged `tigervnc-standalone-server` and `tigervnc-common`.

3. **ChromeDriver download method** - The old chromedriver.storage.googleapis.com endpoint is deprecated. Updated to use the new Chrome for Testing API.

4. **ARM64 (Apple Silicon) support** - Added multi-architecture support:
   - **amd64**: Uses Google Chrome (original behavior maintained)
   - **arm64**: Uses Chromium (compatible alternative that works identically with Selenium)

5. **Base image pinned** - Changed from `ubuntu:latest` to `ubuntu:22.04` for reproducible builds.

**Backward Compatibility:**

- All original functionality is preserved
- The `docker run` command remains unchanged
- VNC server setup process is identical
- Selenium scripts work without modification (a symlink ensures `google-chrome` works on ARM64)
