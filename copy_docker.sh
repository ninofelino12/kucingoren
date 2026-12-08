#!/bin/bash
# Script untuk menyalin folder docker ke remote server
scp -r -P 8022 docker/ u0_a81@192.168.101.14:~
