1. shell F:\\msys2\\usr\\bin\\bash.exe ，根据 \usr\bin\msys-2.0.dll 确定根的位置，msys-2.0.dll模拟 /proc /dev
2. setx BASH_ENV=/home/ig/.bashenv

export CHERE_INVOKING=1 # 不触发 cd /home/ig
export MSYSTEM=UCRT64
. /etc/profile
