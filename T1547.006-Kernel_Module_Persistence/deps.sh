#!/bin/bash
apt-get update -y
apt-get install -y build-essential linux-headers-$(uname -r) kmod
