# #!/bin/bash

# HOSTNAME=$(hostname)
# CPU=$(top -bn1 | awk '/Cpu\(s\)/ {print 100 - $8}')
# MEMORY=$(free | awk '/Mem:/ {printf "%.2f", ($3/$2)*100}')
# DISK=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
# UPTIME=$(awk '{print $1}' /proc/uptime)
# LOAD=$(awk '{print $1}' /proc/loadavg)

# cat <<EOF
# {   
#     "hostname": "$HOSTNAME",
#     "cpu_percent": $CPU,
#     "memory_percent": $MEMORY,
#     "disk_percent": $DISK,
#     "uptime_seconds": $UPTIME,
#     "load_average": $LOAD
# }
# EOF
 

#!/bin/bash

HOSTNAME=$(hostname)
 
 
# SYSTEM METRICS 

CPU=$(top -bn1 | awk '/Cpu\(s\)/ {print 100 - $8}')

MEMORY=$(free | awk '/Mem:/ {printf "%.2f", ($3/$2)*100}')

DISK=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

UPTIME=$(awk '{print $1}' /proc/uptime)

LOAD=$(awk '{print $1}' /proc/loadavg)

 
# NETWORK 

INTERFACE=""
 
DEFAULT_INTERFACE=$(ip route 2>/dev/null | awk '
    $1 == "default" {
        print $5
        exit
}')

# Ignore virtual/special interfaces
case "$DEFAULT_INTERFACE" in
    ""|lo|bonding_masters|erspan0|docker0|br-*|veth*)
        ;;
    *)
        INTERFACE="$DEFAULT_INTERFACE"
        ;;
esac


 
if [ -z "$INTERFACE" ]; then

    for path in /sys/class/net/*; do

        iface=$(basename "$path")

        case "$iface" in
            lo|bonding_masters|erspan0|docker0|br-*|veth*)
                continue
                ;;
        esac

        if [ -f "/sys/class/net/$iface/statistics/rx_bytes" ]; then
            INTERFACE="$iface"
            break
        fi

    done

fi


RX_BYTES=0
TX_BYTES=0

if [ -n "$INTERFACE" ]; then

    RX_BYTES=$(cat \
        "/sys/class/net/$INTERFACE/statistics/rx_bytes" \
        2>/dev/null || echo 0)

    TX_BYTES=$(cat \
        "/sys/class/net/$INTERFACE/statistics/tx_bytes" \
        2>/dev/null || echo 0)

fi
 


# TOP PROCESSES 

TOP_PROCESSES=$(ps -eo comm=,%cpu= --sort=-%cpu | head -6 | tail -5 | awk '
BEGIN {
    printf "["
}
{
    gsub(/"/, "\\\"", $1)

    if (count > 0) {
        printf ","
    }

    printf "{\"name\":\"%s\",\"cpu_percent\":%.2f}", $1, $2

    count++
}
END {
    printf "]"
}')


 
# JSON OUTPUT 

cat <<EOF
{
    "hostname": "$HOSTNAME",

    "cpu_percent": ${CPU:-0},
    "memory_percent": ${MEMORY:-0},
    "disk_percent": ${DISK:-0},

    "uptime_seconds": ${UPTIME:-0},
    "load_average": ${LOAD:-0},

    "network": {
        "interface": "$INTERFACE",
        "rx_bytes": ${RX_BYTES:-0},
        "tx_bytes": ${TX_BYTES:-0}
    },

    "top_processes": $TOP_PROCESSES
}
EOF