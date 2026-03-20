cmake_minimum_required(VERSION 3.16)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(iox_relay_p4)

# Package the Jaspr webapp build output into the 'www' LittleFS partition
# Run 'jaspr build' in p4/webapp first, then copy output to p4/firmware/www/
littlefs_create_partition_image(www ../www FLASH_IN_PROJECT)
