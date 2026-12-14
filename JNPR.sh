#!/bin/bash

export WEBDIR="/usr/share/nginx/html"
export URL="https://iplists.firehol.org/files/firehol_level1.netset"
export URL2="https://iplists.firehol.org/files/firehol_level1.netset"
export URL3="https://iplists.firehol.org/files/firehol_level1.netset"
export USER="nginx"
export GROUP="nginx"

# Remove old files
rm -rf $WEBDIR/srx/*

# Download New File
curl $URL 2>/dev/null | grep -v \# >> $WEBDIR/srx/blocklist.txt
curl $URL2 2>/dev/null | grep -v \# >> $WEBDIR/srx/blocklist.txt
curl $URL3 2>/dev/null | grep -v \# >> $WEBDIR/srx/blocklist.txt

# Output relevant info into txt file
cat $WEBDIR/srx/blocklist.txt | grep "/" >> $WEBDIR/srx/blocked.txt

# Add /32 to all single IP's and delete spaces
cat $WEBDIR/srx/blocklist.txt | grep -v "/" | awk {'print $1,"/32"'} | sed 's/ //g' >> $WEBDIR/srx/blocked.txt

# Find only unique IP's and put them in new fille
cat $WEBDIR/srx/blocked.txt | grep -v 0.0.0.0 | sort -n | uniq >> $WEBDIR/srx/banned.txt

# Remove the blocklist
rm -rf $WEBDIR/srx/blocklist.txt
rm -rf $WEBDIR/srx/blocked.txt

# Compress the banned file
gzip $WEBDIR/srx/banned.txt

mv $WEBDIR/srx/banned.txt.gz $WEBDIR/srx/banned.gz

# Change permissions for nginx
chown $USER:$GROUP $WEBDIR/srx/*
chmod 644 $WEBDIR/srx/*
