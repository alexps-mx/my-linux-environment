#!/bin/sh
# Prints used RAM percentage relative to total RAM (reads only top 3 lines of /proc/meminfo).
exec awk '
/^MemTotal:/     { t = $2 }
/^MemAvailable:/ { a = $2; exit }
END { if (t > 0) printf "RAM %.0f%%", ((t - a) * 100) / t }
' /proc/meminfo
