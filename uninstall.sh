#!/bin/bash

if [ ! -d "$PWD"/hass-armbian ]; then
    echo 'hass-armbian 不存在'
    exit 0
fi

if ! cd hass-armbian; then
    echo -e "进入hass-armbian错误"
    exit 1
fi

if ! docker-compose down; then
    echo '-2'
    exit 1
fi

if ! cd ..; then
    exit 1
fi

echo "$PWD/hass-armbian"
if ! rm -rf hass-armbian; then
    echo '-3'
    exit 1
fi

exit 0
