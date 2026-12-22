# dodanie video do sciezki linux default
# video=HDMI-A-1:1920x1200@60D <dla ekranu 16:10> 
# * flaga D na koncu oznacza Digital (wymuszenie wyscia cyfrowego HDMI / DisplayPort / DVI) - czyli po mojemu.."Pierdol kabel odpalaj cyfrowy monitor",  bez tej flagi bez kabla to tylko
# * rozdzielczosc hdmi zadziala po wpieciu kabla w gniazdo

GRUB_CMDLINE_LINUX_DEFAULT='nowatchdog nvme_load=YES splash loglevel=3 video=HDMI-A-1:1920x1200@60D'


