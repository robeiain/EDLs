#!/bin/bash

export WEBDIR="/usr/share/nginx/html"
export URL="https://iplists.firehol.org/files/firehol_level1.netset"
export URL2="https://iplists.firehol.org/files/firehol_level1.netset"
export URL3="https://iplists.firehol.org/files/firehol_level1.netset"
export USER="nginx"
export GROUP="nginx"

# Remove old files
rm -rf $WEBDIR/panw/*

# Download New File
curl $URL 2>/dev/null | grep -v \# >> $WEBDIR/panw/blocklist.txt
curl $URL2 2>/dev/null | grep -v \# >> $WEBDIR/panw/blocklist.txt
curl $URL3 2>/dev/null | grep -v \# >> $WEBDIR/panw/blocklist.txt

# Output relevant info into txt file
cat $WEBDIR/panw/blocklist.txt | grep "/" >> $WEBDIR/panw/blocked.txt

# Add /32 to all single IP's and delete spaces
cat $WEBDIR/panw/blocklist.txt | grep -v "/" | awk {'print $1,"/32"'} | sed 's/ //g' >> $WEBDIR/panw/blocked.txt

# Find only unique IP's and put them in new fille
cat $WEBDIR/panw/blocked.txt | grep -v 0.0.0.0 | sort -n | uniq >> $WEBDIR/panw/banned.txt

# Remove the blocklist
rm -rf $WEBDIR/panw/blocklist.txt
rm -rf $WEBDIR/panw/blocked.txt

# Change permissions for nginx
chown $USER:$GROUP $WEBDIR/panw/*
chmod 644 $WEBDIR/panw/*
