1. shell F:\\msys2\\usr\\bin\\bash.exe ，根据 \usr\bin\msys-2.0.dll 确定根的位置，msys-2.0.dll模拟 /proc /dev
2. .opencode/opencode.json  →  "shell": "F:\\msys2\\usr\\bin\\bash.exe"

dsh:
```yaml
- id: pwsh-sandbox
  config:
    pwshPath: 'C:\Users\ig\.dsh\profiles\dsh-tui\bash_patch.exe'
```
+bash包装器
4. setx BASH_ENV=/home/ig/.bashenv
```
export CHERE_INVOKING=1 # 不触发 cd /home/ig
export MSYSTEM=UCRT64
export MSYS2_PATH_TYPE=inherit
. /etc/profile
```
AGENTS.md
```
本harness的 shell 工具已直接指向 MSYS2 的 bash，**不再经过 PowerShell**，写命令**一律用 bash 语法**
```
