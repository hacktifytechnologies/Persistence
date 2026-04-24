#!/bin/bash
apt-get update -y
apt-get install -y apache2 php libapache2-mod-php curl
systemctl enable apache2 && systemctl start apache2
