#!/usr/bin/env bash
set -e

source "/opt/ros/${ROS_DISTRO}/setup.bash"
source "/opt/vectornav_ws/install/setup.bash"

exec "$@"