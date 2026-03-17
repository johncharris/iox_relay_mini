#!/bin/sh
cd /opt/iox-relay
exec ./iox_relay_mini_server --mode production --server-id default --logging normal --role monolith
