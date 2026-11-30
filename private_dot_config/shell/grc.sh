# Shared grc configuration.
#
# grc needs a command list because it selects a colour configuration by matching
# the command line. This file owns that list and the enablement check; the
# per-shell modules own only how a wrapper is installed.
#
# Sourced after the early local phase so DISABLE_GRC and GRC_EXTRA_COMMANDS can
# be set in ~/.shellrc.local.

SHELL_GRC_WRAPPER='grc -es --colour=auto'
SHELL_GRC_COMMANDS=''

if [ -z "${DISABLE_GRC:-}" ] && [ "${TERM:-}" != dumb ] && _have grc; then
  SHELL_GRC_COMMANDS='
    ant blkid curl cvs df diff dig docker du env fdisk free id ifconfig
    iostat ip iwconfig journalctl kubectl last lastlog ld ldapsearch lsattr
    lsblk lsmod lsof lspci make mount mvn netstat nmap ping ps semanage
    sensors ss stat sysctl systemctl tcpdump traceroute ulimit uptime vmstat
    who whois
  '

  if [ -n "${GRC_EXTRA_COMMANDS:-}" ]; then
    SHELL_GRC_COMMANDS="$SHELL_GRC_COMMANDS $GRC_EXTRA_COMMANDS"
  fi
fi
