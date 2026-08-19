#!/bin/bash -e
################################################################################
##  File:  configure-snap.sh
##  Desc:  Configure snap
################################################################################

# Source the helpers for use with the script
source $HELPER_SCRIPTS/etc-environment.sh

# Update /etc/environment to include /snap/bin in PATH
# because /etc/profile.d is ignored by `--norc` shell launch option

prepend_etc_environment_path "/snap/bin"

# Put snapd auto refresh on hold
# as it may generate too much traffic on Canonical's snap server
# when they are rolling a new major update out.

# snapd is started automatically, but during image generation
# a unix socket may die, restart snapd.service (and therefore snapd.socket)
# to make sure the socket is alive.

systemctl restart snapd.socket
systemctl restart snapd

# Update existing snaps
snap wait system seed.loaded  # Wait until snapd has fully come back up.
snap watch --last=auto-refresh?  # Complete the last auto-refresh if one's running
snap refresh
snap set system refresh.hold
