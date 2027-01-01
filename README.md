# Seedbox

Docker based seedbox and personnal media server compatible with raspery pi arm64 architecture

All what you need is a clean and fresh docker setup

---

### ✨ Main features

#### **Modern web UI to manage torrents**

Includes [flood modern UI](https://flood.js.org/)  for torrent management. Enjoy a smooth, awesome experience on any device.

#### **optimized torrent client**

It's important to be able to share files you download in order to have a good ratio on your favorite torrent tracker.

Torrents are managed by **rTorrent**

#### **Open vpn support**

A real self-hosted seedbox needs to guarantee anonymity. All services could use openvpn to hide you ip address

#### **Web browser file explorer**

Access download and share all your files over internet in a modern web browser UI based on [FileBrowser Quantum](https://filebrowserquantum.com/)

#### **Media server**

Stream your content with [Jellyfin](https://jellyfin.org/) on `http://<server-ip>:8096`

For TVs and players using DLNA / UPnP, install the **DLNA** plugin from the Jellyfin dashboard (Plugins > Catalog), then restart Jellyfin

If the server is not discovered, empty the "Bind to local network address" field in the Jellyfin dashboard (Networking), then restart it

#### **Samba file server**

Mount your seedbox download folder on any Windows or Linux computer

---

### 🛠️ Installation

1) Clone the project : `git clone https://github.com/Chris3481/seedbox.git`
 
2) Create your .env file : `cp .env.example .env`

3) If you want to enable VPN tunnel, copy your `.ovpn` file into `vpn` folder (you should create it on the root project directory)

4) Run `./seedbox.sh run`

Access flood interface on `http://<server-ip>:3000` 

The flood account is created on the first start, when `data/flood` is empty. Changing `FLOOD_ADMIN_*` afterwards has no effect on an existing account.

### ⬆️ Update

Run `git pull && ./seedbox.sh update` to download the latest images and recreate the containers

Back up `.env`, `data` and `vpn` first.

**Jellyfin 12** only supports direct upgrades from 10.10.7 or later. With an older version, start `lscr.io/linuxserver/jellyfin:10.10.7` once on your data before updating. There is no way back without a backup.

**File Browser, Samba and MiniDLNA** have been replaced. Set `WEB_BROWSER_PASSWORD` and `SAMBA_PASSWORD` in `.env`, create the file browser users again, and remove the old media server with `docker rm -f minidnla`. Docker Compose 2.23.1 or later is required.

**rTorrent 0.16** needs the configuration files and the image of the same release: update both together, and restore `data/rtorrent/sessions` from your backup to go back to 0.9.8.


---

### ⚙️ Configuration 

| Variable               | Description                                                 |      default |
|------------------------|:------------------------------------------------------------|-------------:|
| SEEDBOX_VERSION        | Tag of the flood and rtorrent images in prod mode           |       latest |
| USER_ID                | Host user ID.<br> You can find if with the command `id -u`  |         1000 |
| GROUP_ID               | Host group ID.<br> You can find if with the command `id -g` |         1000 |
| TIMEZONE               | Your timezone.<br>                                          | Europe/Paris |
| ENABLE_VPN             | Use openVpn tunnel.<br> requires installation step 3        |        false |
| TORRENT_CLIENT         | Torrent client, only `rtorrent` is supported                |     rtorrent |
| FLOOD_PORT             | Port to access flood interface                              |         3000 |
| FLOOD_ADMIN_USERNAME   | First flood user name, required                             |              |
| FLOOD_ADMIN_PASSWORD   | First flood user password, required                         |              |
| RTORRENT_PEER_PORT     | Rtorrent port used for peer connexions                      |        50000 |
| RTORRENT_DHT_PORT      | Rtorrent port used for DHT                                  |         6882 |
| WEB_BROWSER_PORT       | Port to access web file browser                             |         8080 |
| WEB_BROWSER_PASSWORD   | Password of the file browser `admin` user, required         |              |
| SAMBA_USERNAME         | Samba user name                                             |      seedbox |
| SAMBA_PASSWORD         | Samba password, required                                    |              |
| BASE_PATH              | Project base path                                           |              |
| DOWNLOAD_FOLDER_PATH   | Download folder path                                        |              |

