#!/bin/bash

echo "##############################"
echo "#     System Uptime Info     #"
echo "##############################"
# -p flag outputs uptime duration only, stripping time, users, and load averages
uptime -p

echo ""
echo "##############################"
echo "#     Current CPU Usage      #"
echo "##############################"
# top requires 2 iterations (-n2) to produce an accurate CPU reading —
# the first iteration has no delta to measure from and always returns 0% idle.
# -d 0.5 shortens the interval between iterations to reduce total wait time.
top -bn2 -d 0.5 | grep "%Cpu(s):" | tail -1 | grep -oP '\d+\.\d+ id' | awk '{print 100 - $1"%"}'

echo ""
echo "##############################"
echo "#       Memory Usage         #"
echo "##############################"
# Reads raw memory values (in KiB) from the Mem: line of free output.
# Converts total, used, and free to GiB (÷ 1024²) and calculates
# each as a percentage of total, then formats into a readable report.
free | grep "Mem:" -w | awk '{printf "Total: %.1fGi\nUsed:  %.1fGi (%.2f%%)\nFree:  %.1fGi (%.2f%%)\n", $2/1024^2, $3/1024^2, $3/$2*100, $4/1024^2, $4/$2*100}'

echo ""
echo "##############################"
echo "#        Disk Usage          #"
echo "##############################"
# Reads raw disk values (in KiB) from the total line of df output.
# Converts total, used, and free to GiB (÷ 1024²); used% is taken
# directly from df's Use% column ($5), free% is calculated as $4/$2*100.
df --total | tail -1 | awk '{printf "Total: %.1fGi\nUsed:  %.1fGi (%s)\nFree:  %.1fGi (%d%%)\n", $2/1024^2, $3/1024^2, $5, $4/1024^2, $4/$2*100}'

echo ""
echo "##############################"
echo "#  Top 5 Processes by CPU    #"
echo "##############################"
# Lists the 5 most CPU-intensive processes at this moment.
# --sort=-%cpu sorts descending; head -6 includes the header line.
ps -eo pid,comm,%cpu --sort=-%cpu | head -6

echo ""
echo "##############################"
echo "#  Top 5 Processes by Memory #"
echo "##############################"
# Lists the 5 most memory-intensive processes at this moment.
# %mem reflects each process's share of total physical RAM.
ps -eo pid,comm,%mem --sort=-%mem | head -6

echo ""
echo "##############################"