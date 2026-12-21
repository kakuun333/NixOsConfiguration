"""在本機匯入 No-IP 環境檔，並將兩項憑證直接加密。"""

import getpass
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import NamedTemporaryFile


key = Path("/var/lib/sops-nix/key.txt")
destination = Path(__file__).resolve().parents[1] / "secrets/laptop.json"


def main():
    if destination.exists():
        sys.exit("密文已存在；請依還原指南使用 sops edit 更新。")
    if not sys.stdin.isatty():
        sys.exit("請在本機互動式終端機執行。")
    sops = shutil.which("sops")
    keygen = shutil.which("age-keygen")
    if not sops or not keygen:
        sys.exit("需要 sops 和 age-keygen，請使用還原指南中的 nix shell 指令。")

    subprocess.run(["sudo", "-v"], check=True)
    # 完整保留 systemd EnvironmentFile 的引號與跳脫字元。
    env_file = subprocess.check_output(
        ["sudo", "cat", "/etc/default/noip-duc"], text=True
    )
    if not env_file.strip():
        sys.exit("現有的 No-IP 憑證檔是空的。")
    password = getpass.getpass("RustDesk 固定密碼（輸入時不顯示）：")
    if not password or password != getpass.getpass("再次輸入固定密碼："):
        sys.exit("密碼為空或兩次輸入不一致。")

    subprocess.run(["sudo", "install", "-d", "-m", "0700", key.parent], check=True)
    if subprocess.run(["sudo", "test", "-e", key]).returncode != 0:
        subprocess.run(["sudo", keygen, "-o", key], check=True)
    recipient = subprocess.check_output(["sudo", keygen, "-y", key], text=True).strip()

    destination.parent.mkdir(exist_ok=True)
    with NamedTemporaryFile(dir=destination.parent) as encrypted:
        subprocess.run(
            [sops, "encrypt", "--age", recipient, "--filename-override",
             destination.name, "--input-type", "json",
             "--output-type", "json"],
            input=json.dumps({"rustdesk-password": password, "noip-env": env_file}),
            text=True, stdout=encrypted, check=True,
        )
        # 測試磁碟上的私鑰確實可解開這份密文，再讓 flake 使用它。
        subprocess.run(
            ["sudo", "env", f"SOPS_AGE_KEY_FILE={key}", sops, "decrypt",
             "--input-type", "json", "--output-type", "json", encrypted.name],
            stdout=subprocess.DEVNULL, check=True,
        )
        os.link(encrypted.name, destination)
    print("已加密並驗證 secrets/laptop.json。請備份 age 私鑰，並依指南套用設定。")


if __name__ == "__main__":
    main()
