#!/bin/sh
/usr/bin/update-desktop-database -q /usr/share/applications || :
/usr/bin/gtk-update-icon-cache -f -t /usr/share/icons/hicolor || :