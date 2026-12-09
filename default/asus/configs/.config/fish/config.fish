source /usr/share/cachyos-fish-config/cachyos-config.fish


# yazi pozostanie tam gdzie wszedlem yazi
function y
	set tmp (mktemp -t "yazi-cwd.XXXXXX")
	yazi $argv --cwd-file="$tmp"
	if set cwd (command cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
		builtin cd -- "$cwd"
	end
	rm -f -- "$tmp"
end

alias pogoda='curl -s "wttr.in/Turek"'
alias pogoda1='curl -s "wttr.in/Turek?m&1"'
# alias sc 'scrcpy -S'
alias sc 'scrcpy --turn-screen-off --stay-awake'
alias reload 'source ~/.config/fish/config.fish'
alias nfs 'sudo mount 192.168.10.55:/mnt/nfs /mnt/nfs'
alias copy 'rsync -ah --info=progress2'
alias sudo="sudo "
alias scan='sudo nmap -sn 192.168.10.0/24'
alias rozpakuj 'bsdtar -xvf'
alias lop 'sudo losetup -P -f --show'
alias cpu 'cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq'
alias wget 'wget -c '
alias snaper 'sudo snapper list'
alias save-git='git add . && git commit -m "auto-save: $(date)" && git push'
alias pobierz='yt-dlp -o "~/Wideo/Dokumenty_YT/%(title)s.%(ext)s"'
alias zassaj='yt-dlp -f "bestvideo+bestaudio/best" -o "~/Wideo/%(title)s.%(ext)s"'
alias odcinek='yt-dlp --no-playlist'
alias wiek='yt-dlp --cookies-from-browser firefox'
alias dubbing='yt-dlp -f "bestvideo+bestaudio[language=pl]/best"'
set -gx ROOT (pwd)
alias fix='env LD_PRELOAD=$ROOT/fix.so MALLOC_CHECK_=0 $ROOT/Linux/amd64/bin/emu -r $ROOT $argv'
alias nie-zdychaj 'sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target'
alias zdychaj 'sudo systemctl unmask sleep.target suspend.target hibernate.target hybrid-sleep.target'
alias klucz 'ssh-keygen -t ed25519'
alias skopiuj-klucz "ssh-copy-id"

# Poprawka aliasów eza po zmianach w aktualizacji systemu
#alias ls='eza -al --color=always --group-directories-first --icons=always'
#alias la='eza -a --color=always --group-directories-first --icons=always'
#alias ll='eza -l --color=always --group-directories-first --icons=always'
#alias lt='eza -aT --color=always --group-directories-first --icons=always'

function scan-all
    echo "--- SKANOWANIE LAN (PlanX) ---"
    sudo nmap -sn 192.168.10.0/24 | grep "Nmap scan report for"
    echo "----------------------------"
    nmcli -t -f SIGNAL,SSID dev wifi | sort -rn | head -n 3
end

# Funkcja do JEDNORAZOWEGO odpalenia Windowsa
function boot-win
    # 1. Znajduje numer wpisu Windows Boot Manager w NVRAM
    set win_num (efibootmgr | grep -i "Windows Boot Manager" | head -n1 | cut -d't' -f2 | cut -d'*' -f1)
    
    if test -n "$win_num"
        echo "Ustawiam jednorazowy boot dla Windowsa (ID: $win_num)..."
        sudo efibootmgr -n $win_num
        echo "Restartuję komputer..."
        sudo reboot
    else
        echo "BŁĄD: Nie znaleziono Windows Boot Manager w NVRAM!"
    end
end

# Zmienna wymuszająca wsparcie ROCm dla RX 7600
set -gx HSA_OVERRIDE_GFX_VERSION 11.0.0

function kopiuj
    rsync -aHAX --info=progress2 $argv[1] $argv[2]
end

# Switch monitor to Raspberry Pi (HDMI-1)
function to_pi --description "Przełącza monitor Lenovo na Raspberry Pi 5 (HDMI-1)"
    echo "Przełączanie źródła na HDMI-1 (Pi 5)..."
    ddcutil setvcp 60 0x11
end

# Switch monitor to PC (DisplayPort-1)
function to_pc --description "Przełącza monitor Lenovo na PC (DisplayPort-1)"
    echo "Przełączanie źródła na DisplayPort-1 (PC)..."
    ddcutil setvcp 60 0x0f
end

# Intelligent Toggle
function to_gle --description "Przełącza wejście DP <-> HDMI"
    set -l current (ddcutil getvcp 60 --brief | awk '{print $4}')
    if test "$current" = "0x0f"
        to_pi
    else
        to_pc
    end
end

# Wybudź laptopa Acer Aspire (adres MAC karty USB-Ethernet)
function wake-aspire
    echo "Wysyłam pakiet Magic Packet do Aspire (00:e0:4c:45:a0:71)..."
    wakeonlan 70:15:fb:73:94:ac
end

# Uśpij laptopa zdalnie przez SSH
function sleep-aspire
    echo "Wysyłam sygnał uśpienia do Aspire..."
    ssh aspire@192.168.10.162 "systemctl suspend"
end

# Hibernuj laptopa zdalnie przez SSH
function hibernuj-aspire
    echo "Wysyłam sygnał hibernacji do Aspire..."
    ssh aspire@192.168.10.162 "systemctl hibernate"
end

function plan-pi --description "Przełącza całe stanowisko na Raspberry Pi"
    echo "=== Plan-X → Raspberry Pi ==="

    # Najpierw monitor
    ddcutil setvcp 60 0x11

    # Odpal sender w tle
    python ~/planx-input-send.py >/tmp/planx-input-send.log 2>&1 &

    set -l pid $last_pid

    echo $pid > ~/.cache/planx-input.pid

    echo "Monitor: HDMI"
    echo "Input:   Pi"
    echo "Sender:  PID $pid"
end

function plan-pc --description "Przełącza całe stanowisko z powrotem na PC"
    echo "=== Plan-X → PC ==="

    if test -f ~/.cache/planx-input.pid

        set -l pid (cat ~/.cache/planx-input.pid)

        if kill -0 $pid 2>/dev/null
            echo "Zatrzymuję Input Sender (PID $pid)..."
            kill $pid

            # Daj Pythonowi chwilę na ungrab()
            sleep 0.2
        end

        rm -f ~/.cache/planx-input.pid
    else
        echo "Sender nie ma zapisanego PID."
    end

    ddcutil setvcp 60 0x0f

    echo "Monitor: DisplayPort"
    echo "Input:   PC"
end

# opencode
fish_add_path /home/asus/.opencode/bin

# QNX-xen-qemu eksperyment
#fish_add_path /home/asus/bin

# QNX SDP — środowisko CTI 8.0.5r1 dla Raspberry Pi 5
function qnx
    bash -c 'source "$HOME/repo/qnx800/qnxsdp-env.sh"; exec bash'
end

# English diagnostic messages for build tools
#set -gx LANG en_US.UTF-8
set -gx LC_MESSAGES C


# zdalne-cli-pisanie-smsow
## kontakty
#ssh -p 8022 u0_a202@192.168.10.226 termux-contact-list | jq '.[] | select(.name | ascii_downcase | contains("mama")) | .number'
## sms na numer 
#termux-sms-send -n +48516606803 np do luski
# ssh -p 8022 u0_a202@192.168.10.226 termux-sms-send -n <numer> <<tekst>>


alias phone-run 'adb connect 192.168.10.226:5555'
alias phone-gui 'scrcpy -s 192.168.10.226:5555'
alias phone-list 'ssh -p 8022 u0_a202@192.168.10.226 termux-contact-list'
alias phone-sms 'ssh -p 8022 u0_a202@192.168.10.226 termux-sms-send -n'
alias phone-last-call 'ssh -p 8022 u0_a202@192.168.10.226 termux-call-log'
alias phone 'ssh -p 8022 u0_a202@192.168.10.226'

# nie odczytane wiadomosci 
alias phone-inbox='ssh -p 8022 u0_a202@192.168.10.225 termux-sms-list --message-selection="type == 1" --message-limit=3'

# schowek sms
function psend
    ssh -p 8022 u0_a202@192.168.10.226 termux-sms-send -n 533456778 "$argv"
end

#    set -gx MTK_HOME "$HOME/tools/mtkclient"
#    set -gx MTK_PYTHON "$MTK_HOME/.venv/bin/python"
#    set -gx MTK_PRELOADER "~/tools/mtkclient/recovery-notes/rom-eea/merlin_eea_global_images_V13.0.3.0.SJOEUXM_20221130.0000.00_12.0_eea/images/preloader_merlin.bin"

# Inferno64 development environment
#set -gx ROOT "$HOME/inferno64-custom"
#set -gx objtype amd64
#fish_add_path "$ROOT/Linux/$objtype/bin"

# obszar testow zdalnego guissh :D 

#if test -z "$WAYLAND_DISPLAY"; and test -S /run/user/(id -u)/wayland-1
#    set -gx WAYLAND_DISPLAY wayland-1
#    set -gx XDG_RUNTIME_DIR /run/user/(id -u)
#end


