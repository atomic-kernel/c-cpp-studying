1. shell F:\\msys2\\usr\\bin\\bash.exe ，根据 \usr\bin\msys-2.0.dll 确定根的位置，msys-2.0.dll模拟 /proc /dev
2. setx BASH_ENV=/home/ig/.bashenv

export CHERE_INVOKING=1 # 不触发 cd /home/ig
export MSYSTEM=UCRT64
. /etc/profile


AGENTS.md

# 本地执行约定（Windows + MSYS2 bash）

本项目的 shell 工具已直接指向 MSYS2 的 bash，**不再经过 PowerShell**：

```
.opencode/opencode.json  →  "shell": "F:\\msys2\\usr\\bin\\bash.exe"
```

所以写的命令**一律用 bash 语法**。
