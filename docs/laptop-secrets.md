# 筆電憑證與重灌還原

這台筆電使用 sops-nix 管理 RustDesk 固定密碼與 dynv6 HTTP token。Git 可保存加密的 `secrets/laptop.json`。能解開它的 age 私鑰位於 `/var/lib/sops-nix/key.txt`，請另外備份到加密的離線儲存裝置或密碼管理器。

## 首次建立密文

若已有 `secrets/laptop.json`，請依下方的重灌或更新步驟操作。首次建立時，請在本機終端機輸入兩次 RustDesk 固定密碼，再輸入 dynv6 zone 和 HTTP token。若尚未建立 zone，可直接按 Enter 略過，日後再加入。工具會建立或沿用 root 專用的 age 私鑰，並實際解密一次以驗證密文。

```bash
cd /etc/nixos
nix shell --inputs-from . nixpkgs#age nixpkgs#sops nixpkgs#python3 -c python3 scripts/init-laptop-secrets.py
git add secrets/laptop.json
sudo nixos-rebuild switch --flake .#kaku-laptop
```

請將密文與 Nix 設定一併備份。套用後，sops-nix 會將 RustDesk 密碼放在 `/run/secrets/rustdesk-password`。若密文含有 `dynv6-env`，系統也會啟用 dynv6 計時器。

## 重灌

1. 洗掉磁碟前，確認備份中有這份 NixOS 設定、`flake.lock`、最新的 `secrets/laptop.json` 和對應的 age 私鑰。RustDesk 的設備 ID 由 RustDesk 另外管理，固定密碼本身無法還原舊 ID。
2. 在 NixOS 安裝環境把設定庫還原到 `/mnt/etc/nixos`。確認目標根檔案系統已掛載到 `/mnt`，再還原原本的 age 私鑰。下例的 `/path/to/backup/key.txt` 請換成備份檔所在位置。

   ```bash
   sudo install -d -m 0700 /mnt/var/lib/sops-nix
   sudo install -m 0600 /path/to/backup/key.txt /mnt/var/lib/sops-nix/key.txt
   sudo nixos-install --flake /mnt/etc/nixos#kaku-laptop
   ```

   若已進入重灌好的系統，將上述兩個目的地去掉 `/mnt`，然後執行 `sudo nixos-rebuild switch --flake /etc/nixos#kaku-laptop`。只要密文和原私鑰相符，就能沿用已儲存的憑證。若唯一的私鑰遺失，就需要重新提供憑證並以新金鑰加密。

3. 開機後檢查 RustDesk。兩個服務都應顯示 `active`，密碼套用服務的 `active (exited)` 代表已收到成功回覆。最後從另一台裝置以固定密碼連線。

   ```bash
   systemctl is-active rustdesk.service rustdesk-password.service
   sudo stat -Lc '%a %U %n' /run/secrets/rustdesk-password
   ```

4. 若已啟用 dynv6，確認計時器為 `active`，並依下方步驟檢查更新紀錄。兩個憑證檔的預設擁有者皆為 root，權限為 `0400`。

   ```bash
   systemctl is-active dynv6-ipv4.timer
   systemctl show dynv6-ipv4.service -p EnvironmentFiles
   sudo stat -Lc '%a %U %n' /run/secrets/dynv6-env
   ```

## 更新憑證

### 啟用 dynv6 的 IPv4 更新

在 dynv6 建立網站要使用的 zone，並取得該 zone 的 HTTP token。在筆電執行下方的 `sops edit` 指令，在 JSON 根物件新增或修改以下欄位，將範例值換成實際資料。字串中的 `\n` 會在解密後成為兩行 systemd 環境設定。

```json
"dynv6-env": "DYNV6_ZONE=example.dynv6.net\nDYNV6_TOKEN=YOUR_HTTP_TOKEN"
```

儲存密文並 rebuild 後，`dynv6-ipv4.timer` 會在開機約 1 分鐘後首次檢查，之後每 30 分鐘檢查一次。只有 NetworkManager 的 `home-ethernet` 名稱、UUID 與介面都符合設定且已連線時，才會透過該介面更新 A 記錄。其他情況會略過更新，保留原本的 IP。手動啟動服務也會執行相同檢查。

`home-ethernet` 已啟用自動連線。若在外面插上網路線，請確認使用的是其他連線設定檔。可執行以下指令查看目前連線並測試更新：

```bash
nmcli -f NAME,DEVICE,STATE connection show --active
sudo systemctl start dynv6-ipv4.service
journalctl -u dynv6-ipv4.service -n 10 --no-pager
systemctl list-timers dynv6-ipv4.timer
```

### 編輯筆電密文並套用

```bash
cd /etc/nixos
sudo env SOPS_AGE_KEY_FILE=/var/lib/sops-nix/key.txt sops edit secrets/laptop.json
sudo nixos-rebuild switch --flake .#kaku-laptop
```

修改 `rustdesk-password` 或 `dynv6-env` 後，sops-nix 會在套用設定時重新啟動對應的服務。請同步備份更新後的密文。RustDesk 1.5.5 的官方 `--password` 指令透過程序參數接收密碼，套用瞬間可讀取該程序命令列的本機使用者可能看得到密碼。
