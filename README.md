# Seedbox

Docker based seedbox and personal media server, compatible with the Raspberry Pi (arm64) and amd64

All you need is Docker with Docker Compose 2.23.1 or later

---

### ✨ Main features

#### **Modern web UI to manage torrents**

Includes [flood modern UI](https://flood.js.org/)  for torrent management. Enjoy a smooth, awesome experience on any device.

#### **Optimized torrent client**

It's important to be able to share files you download in order to have a good ratio on your favorite torrent tracker.

Torrents are managed by **rTorrent**

#### **OpenVPN support**

Flood and rTorrent can use an OpenVPN tunnel to hide your IP address from the other peers. Jellyfin, Samba and File Browser do not use the tunnel

#### **Web browser file explorer**

Access, download and share all your files in a modern web browser UI based on [FileBrowser Quantum](https://filebrowserquantum.com/)

#### **Media server**

Stream your content with [Jellyfin](https://jellyfin.org/). The download folder is available as `/data/movies` when you add a library

For TVs and players using DLNA / UPnP, install the **DLNA** plugin from the Jellyfin dashboard (Plugins > Catalog), then restart Jellyfin

If the server is not discovered, empty the "Bind to local network address" field in the Jellyfin dashboard (Networking), then restart it

#### **Samba file server**

Mount your seedbox download folder on any Windows or Linux computer

---

### 🛠️ Installation

1) Clone the project : `git clone https://github.com/Chris3481/seedbox.git`
 
2) Create your .env file : `cp .env.example .env`, then set `FLOOD_ADMIN_USERNAME`, `FLOOD_ADMIN_PASSWORD`, `WEB_BROWSER_PASSWORD` and `SAMBA_PASSWORD`

   Do not use spaces, quotes or backslashes in the values

3) If you want to enable the VPN tunnel, create a `vpn` folder in the project, copy your OpenVPN file as `vpn/raspberry.ovpn` (this exact name), and set `ENABLE_VPN=true`

4) Run `./seedbox.sh run`

### 🌐 Access

| Service      | Address                                   | Account                                         |
|--------------|:------------------------------------------|:------------------------------------------------|
| Flood        | `http://<server-ip>:3000`                 | `FLOOD_ADMIN_USERNAME` / `FLOOD_ADMIN_PASSWORD` |
| File Browser | `http://<server-ip>:8080`                 | `admin` / `WEB_BROWSER_PASSWORD`                |
| Jellyfin     | `http://<server-ip>:8096`                 | created on the first visit                      |
| Samba        | `\\<server-ip>\raspberry` (port 445)     | `SAMBA_USERNAME` / `SAMBA_PASSWORD`             |

The web interfaces use plain HTTP: do not expose these services directly on the internet, use a VPN or an HTTPS reverse proxy.

The Flood account is created on the first start, when `data/flood` is empty. Changing `FLOOD_ADMIN_*` afterwards does not change an existing account. If you change the password in Flood, update `.env` too: it is used on each start to show the disk usage.

Flood shows the disk usage as `/download`: it is the usage of the whole disk, not the size of the folder.

### 🕹️ Commands

| Command                 | Description                                                  |
|-------------------------|:-------------------------------------------------------------|
| `./seedbox.sh run`      | Start the services                                           |
| `./seedbox.sh stop`     | Stop the services and remove their containers, data is kept  |
| `./seedbox.sh restart`  | Stop, then start the services                                |
| `./seedbox.sh update`   | Download or build the images, then recreate the containers   |
| `./seedbox.sh logs`     | Follow the logs                                              |

Every command accepts a comma separated list of services, for example `./seedbox.sh restart seedbox,media` :

- `all` : every service (default)
- `vpn` : VPN tunnel, when `ENABLE_VPN=true`
- `seedbox` : Flood and rTorrent, with the VPN when it is enabled
- `media` : Samba and File Browser
- `streaming` : Jellyfin

### ⬆️ Update

Run `git pull && ./seedbox.sh update` to download the latest images and recreate the containers

Back up `.env`, `data` and `vpn` first.

**BASE_PATH** has been removed: `data`, `logs` and `vpn` are always in the project folder. If your `BASE_PATH` was another folder, stop the services and move these three folders into the project before updating.

**Jellyfin 12** only supports direct upgrades from 10.10.7 or later. With an older version, start `lscr.io/linuxserver/jellyfin:10.10.7` once on your data before updating. There is no way back without a backup.

**File Browser, Samba and MiniDLNA** have been replaced. Set `WEB_BROWSER_PASSWORD` and `SAMBA_PASSWORD` in `.env`, create the file browser users again, and remove the old media server with `docker rm -f minidnla`.

**rTorrent 0.16** needs the configuration files and the image of the same release: update both together, and restore `data/rtorrent/sessions` from your backup to go back to 0.9.8.


---

### ⚙️ Configuration 

| Variable               | Description                                                 |      default |
|------------------------|:------------------------------------------------------------|-------------:|
| RUN_MODE               | `prod` downloads the flood and rtorrent images, `dev` builds them locally | prod |
| SEEDBOX_VERSION        | Tag of the flood and rtorrent images in prod mode           |       latest |
| USER_ID                | Host user ID.<br> You can find it with the command `id -u`  |         1000 |
| GROUP_ID               | Host group ID.<br> You can find it with the command `id -g` |         1000 |
| TIMEZONE               | Your timezone.<br>                                          | Europe/Paris |
| ENABLE_VPN             | Use the OpenVPN tunnel.<br> Requires installation step 3    |        false |
| TORRENT_CLIENT         | Torrent client, only `rtorrent` is supported                |     rtorrent |
| FLOOD_PORT             | Port to access flood interface                              |         3000 |
| FLOOD_ADMIN_USERNAME   | First flood user name, required                             |              |
| FLOOD_ADMIN_PASSWORD   | First flood user password, required                         |              |
| RTORRENT_PEER_PORT     | Rtorrent port used for peer connections                     |        50000 |
| RTORRENT_DHT_PORT      | Rtorrent port used for DHT                                  |         6882 |
| WEB_BROWSER_PORT       | Port to access web file browser                             |         8080 |
| WEB_BROWSER_PASSWORD   | Password of the file browser `admin` user, required         |              |
| SAMBA_USERNAME         | Samba user name                                             |      seedbox |
| SAMBA_PASSWORD         | Samba password, required                                    |              |
| DOWNLOAD_FOLDER_PATH   | Download folder: absolute path, or path relative to the project starting with `./` | ./downloads |

