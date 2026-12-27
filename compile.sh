#!/bin/bash

[[ ! -e /usr/bin/pkg-config ]] && pacman -Sy --noconfirm pkgconfig

SECONDS=0

arch=$( uname -m )
if [[ $arch == armv6l ]]; then
	args='
-Wno-psabi
-idirafter /usr/include
'
elif [[ $arch == armv7l ]]; then
	args='
-Wno-psabi
'
fi
args="
$( [[ ! $1 ]] && echo -O2 )
$args
_status.cpp
-o /srv/http/bash/status
$( pkg-config --cflags --libs alsa dbus-1 libcurl libmpdclient libsystemd libupnpp taglib )
"
if [[ $arch == armv6l ]]; then
	args+='
-Wl,--disable-new-dtags
-Wl,--dynamic-linker=/args/armv6-new/lib/ld-linux-armhf.so.3
-Wl,-rpath,/args/armv6-new/lib:/usr/lib
'
fi
echo 
echo g++ $args
echo ...

g++ $args

if [[ $? == 0 ]]; then
	cp /srv/http/bash/status{,.$arch}
	echo Compile duration: $SECONDS seconds
fi