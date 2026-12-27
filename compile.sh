#!/bin/bash

[[ ! -e /usr/bin/pkg-config ]] && pacman -Sy --noconfirm pkgconfig

SECONDS=0

arch=$( uname -m )
if [[ $arch == armv6l ]]; then
	opt='
-Wno-psabi
-idirafter /usr/include
'
elif [[ $arch == armv7l ]]; then
	opt='
-Wno-psabi
'
fi
opt="
$( [[ ! $1 ]] && echo -O2 )
$opt
_status.cpp
-o /srv/http/bash/status
$( pkg-config --cflags --libs alsa dbus-1 libcurl libmpdclient libsystemd libupnpp taglib )
"
if [[ $arch == armv6l ]]; then
	opt+='
-Wl,--disable-new-dtags
-Wl,--dynamic-linker=/opt/armv6-new/lib/ld-linux-armhf.so.3
-Wl,-rpath,/opt/armv6-new/lib:/usr/lib
'
fi
echo 
echo g++ $opt
echo ...

g++ $opt

if [[ $? == 0 ]]; then
	cp /srv/http/bash/status{,.$arch}
	echo Compile duration: $SECONDS seconds
fi