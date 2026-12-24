"""在本機加密 RustDesk 固定密碼與選填的 dynv6 憑證。"""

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
    password = getpass.getpass("RustDesk 固定密碼（輸入時不顯示）：")
    if not password or password != getpass.getpass("再次輸入固定密碼："):
        sys.exit("密碼為空或兩次輸入不一致。")

    secrets = {"rustdesk-password": password}
    zone = input("dynv6 zone（留空可稍後啟用）：").strip()
    if zone:
        token = getpass.getpass("dynv6 HTTP token（輸入時不顯示）：").strip()
        if not token:
            sys.exit("dynv6 HTTP token 不可為空。")
        secrets["dynv6-env"] = f"DYNV6_ZONE={zone}\nDYNV6_TOKEN={token}"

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
            input=json.dumps(secrets),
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
