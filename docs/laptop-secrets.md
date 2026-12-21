# 筆電憑證與重灌還原

這台筆電使用 sops-nix 管理 RustDesk 固定密碼與 No-IP DDNS Key。Git 可保存加密的 `secrets/laptop.json`。能解開它的 age 私鑰位於 `/var/lib/sops-nix/key.txt`，請另外備份到加密的離線儲存裝置或密碼管理器。

## 在目前的筆電上首次匯入

在本機終端機執行以下指令。匯入工具會用 sudo 讀取現有的 `/etc/default/noip-duc`，並請你輸入兩次要沿用的 RustDesk 固定密碼。它會建立或沿用 root 專用的 age 私鑰，並實際解密一次以驗證密文。

```bash
cd /etc/nixos
nix shell --inputs-from . nixpkgs#age nixpkgs#sops nixpkgs#python3 -c python3 scripts/init-laptop-secrets.py
git add secrets/laptop.json
sudo nixos-rebuild switch --flake .#kaku-laptop
```

請將密文與這次修改的 Nix 設定一併納入版本控制或備份。首次匯入前，原有的 No-IP 檔案和 RustDesk 設定仍會生效。匯入後，systemd 從 `/run/secrets/noip-env` 載入 DDNS Key；確認更新成功後，可移除已停用的舊明文檔 `/etc/default/noip-duc`。

## 重灌

1. 洗掉磁碟前，確認備份中有這份 NixOS 設定、`flake.lock`、最新的 `secrets/laptop.json` 和對應的 age 私鑰。RustDesk 的設備 ID 由 RustDesk 另外管理，固定密碼本身無法還原舊 ID。
2. 在 NixOS 安裝環境把設定庫還原到 `/mnt/etc/nixos`。確認目標根檔案系統已掛載到 `/mnt`，再還原原本的 age 私鑰。下例的 `/path/to/backup/key.txt` 請換成備份檔所在位置。

   ```bash
   sudo install -d -m 0700 /mnt/var/lib/sops-nix
   sudo install -m 0600 /path/to/backup/key.txt /mnt/var/lib/sops-nix/key.txt
   sudo nixos-install --flake /mnt/etc/nixos#kaku-laptop
   ```

   若已進入重灌好的系統，將上述兩個目的地去掉 `/mnt`，然後執行 `sudo nixos-rebuild switch --flake /etc/nixos#kaku-laptop`。只要密文和原私鑰相符，就能沿用兩項憑證。若唯一的私鑰遺失，就需要重新提供兩項憑證並以新金鑰加密。

3. 開機後檢查服務狀態與 No-IP 憑證來源。

   ```bash
   systemctl is-active rustdesk.service rustdesk-password.service noip-duc.service
   systemctl show noip-duc.service -p EnvironmentFiles
   sudo stat -Lc '%a %U %n' /run/secrets/{rustdesk-password,noip-env}
   ```

   三個服務都應顯示 `active`。RustDesk 密碼套用服務顯示 `active (exited)` 代表已收到成功回覆。No-IP 的環境檔應指向 `/run/secrets/noip-env`，兩個 secret 檔案預設皆為 root 擁有、權限 0400。最後從另一台裝置以固定密碼連線，並在 No-IP 後台確認主機名稱指向目前的對外 IP。

## 更新憑證

```bash
cd /etc/nixos
sudo env SOPS_AGE_KEY_FILE=/var/lib/sops-nix/key.txt sops edit secrets/laptop.json
sudo nixos-rebuild switch --flake .#kaku-laptop
```

修改 `rustdesk-password` 或 `noip-env` 後，sops-nix 會在套用設定時重新啟動對應的服務。請同步備份更新後的密文。RustDesk 1.5.5 的官方 `--password` 指令透過程序參數接收密碼，套用瞬間可讀取該程序命令列的本機使用者可能看得到密碼。
