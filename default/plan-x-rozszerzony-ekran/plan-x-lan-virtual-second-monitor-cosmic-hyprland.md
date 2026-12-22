
Plan-X: Bezprzewodowy drugi monitor (COSMIC PC → Hyprland Laptop)

Architektura:
• Host (PC asus, 192.168.10.107): CachyOS + COSMIC (Wayland) + Radeon RX 7600 (enkodowanie sprzętowe VAAPI) + Sunshine.
• Klient (Laptop aspire, 192.168.10.162): CachyOS + Hyprland (Lua config) + Intel Iris Xe (dekodowanie VAAPI) + Moonlight.
• Parametry po Wi-Fi: 60.00 FPS, ~2 ms opóźnienia sieciowego, 0.00% utraconych klatek.

1. Wirtualny monitor HDMI w jądrze (PC asus)

Wymuszenie aktywności niepodłączonego wyjścia HDMI-A-1 w natywnej rozdzielczości matrycy laptopa (16:10, 1920x1200).
1. Edycja /etc/default/grub:text
GRUB_CMDLINE_LINUX_DEFAULT='nowatchdog nvme_load=YES splash loglevel=3 video=HDMI-A-1:1920x1200@60D'
Używaj kodu z rozwagą.
(Flaga D wymusza sygnał cyfrowy mimo braku fizycznego kabla).
2. Regeneracja GRUB-a i reboot:bash
sudo grub-mkconfig -o /boot/grub/grub.cfg
Używaj kodu z rozwagą.
3. Układ w COSMIC (Ustawienia → Wyświetlacz):
	• Przeciągnąć HDMI-A-1 na prawą stronę głównego ekranu DP-1.
	• Tryb: Nie stosuj Lustrzanego Odbicia (rozszerzony).
	• Skala HDMI-A-1: 100%.

2. Konfiguracja serwera Sunshine (PC asus)

Panel webowy: https://localhost:47990
• Audio/Video → Display Id: HDMI-A-1
• Advanced → Force a Specific Capture Method: KMS (działa bezpośrednio z DRM/amdgpu bez czerni i artefaktów PipeWire).
• Advanced → Przechwytywanie na pionowym blankiecie (KMS): Odznaczone (brak sprzętowego vblank na wirtualnym porcie).
• Advanced → Force a Specific Encoder: VAAPI (stabilne kodowanie na RX 7600 bez błędów 10-bit).
• (Opcjonalnie) Uruchomienie jako usługa użytkownika w tle:bash
systemctl --user enable --now sunshine
Używaj kodu z rozwagą.

3. Reguły okna w Hyprlandzie (Laptop aspire)

Dodanie reguły do ~/.config/hypr/config/windowrules.lua, aby Moonlight lądował bezpośrednio na 5. obszarze roboczym na prawdziwym pełnym ekranie (fullscreen_state = 1) i bez przezroczystości:
lua
-- Second Monitor (COSMIC PC via Moonlight)
hl.window_rule({
    match            = { class = "^(com\\.moonlight_stream\\.Moonlight)$" },
    workspace        = 5,
    fullscreen_state = 1,
    sync_fullscreen  = true,
    opacity          = "1.0 override",
})
Używaj kodu z rozwagą.
(W ustawieniach klienta Moonlight ustawić: Resolution 1920x1200, FPS 60, Display Mode Fullscreen, Video Decoder Hardware (VAAPI)).

4. Automatyzacja w Fishu bez dotykania laptopa (PC asus)

Funkcje do dopisania w ~/.config/fish/config.fish na PC. Wykorzystują istniejący wake-aspire, czekają na podniesienie SSH i odpalają Moonlighta bezpośrednio w sesji Wayland Hyprlanda na laptopie (WAYLAND_DISPLAY=wayland-1).
(Uwaga: nazwa hosta w Moonlight musi zgadzać się z nazwą widoczną w GUI Moonlighta na laptopie – np. asus lub asus-sunshine.local, a aplikacja to zazwyczaj Desktop).
fish
function screen-on --description "Wybudza Aspire i odpala na nim drugi monitor PC (Moonlight WS 5)"
    echo "=== Plan-X: Uruchamianie drugiego monitora na Aspire ==="

    # 1. Sprawdź czy laptop już żyje, jeśli nie - wyślij Magic Packet
    if not ping -c 1 -W 1 192.168.10.162 >/dev/null 2>&1
        wake-aspire
        echo "Czekam na wstanie Aspire po Wi-Fi..."
        while not nc -z -w 1 192.168.10.162 22 >/dev/null 2>&1
            sleep 1
        end
        # Krótka pauza na pełne załadowanie Hyprlanda po logowaniu
        sleep 3
    end

    # 2. Uruchom Moonlight w sesji Wayland laptopa (odpali się od razu na WS 5 w fullscreen)
    ssh aspire@192.168.10.162 'WAYLAND_DISPLAY=wayland-1 XDG_RUNTIME_DIR=/run/user/$(id -u) nohup moonlight stream asus Desktop >/tmp/moonlight.log 2>&1 &'

    echo "Drugi ekran gotowy na Aspire (Workspace 5). Wyjedź kursorem w prawo!"
end

function screen-off --description "Zamyka strumień Moonlight na Aspire"
    echo "Zamykam drugi ekran na Aspire..."
    ssh aspire@192.168.10.162 "pkill -f 'moonlight stream'"
end
Używaj kodu z rozwagą.

Obsługa na co dzień:

• screen-on na PC → budzi Aspire ze stanu S4, czeka na sieć i bez dotykania laptopa przerzuca prawy ekran COSMIC-a na 5. pulpit Hyprlanda.
• screen-off na PC → zamyka strumień na laptopie.
• Skróty awaryjne w oknie Moonlighta: Ctrl + Alt + Shift + X (okno/pełny ekran), Ctrl + Alt + Shift + Q (wyjście).
Jeśli chcesz, możemy jeszcze dopisać do screen-on automatyczne włączanie wyjścia HDMI-A-1 przez cosmic-randr dopiero w momencie odpalenia komendy (żeby wirtualny monitor nie wisiał w systemie, kiedy z niego nie korzystasz) – daj znać, czy chcesz taki wariant!
