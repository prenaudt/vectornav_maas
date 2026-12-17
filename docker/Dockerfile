FROM ros:jazzy-ros-base

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG USERNAME=ubuntu

ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=jazzy
ENV ROS_WS=/opt/vectornav_ws

# Install build tools required for a ROS 2 source workspace.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        git \
        python3-colcon-common-extensions \
        python3-rosdep \
    && rm -rf /var/lib/apt/lists/*

# Initialize rosdep if the base image has not already initialized it.
RUN if [[ ! -e /etc/ros/rosdep/sources.list.d/20-default.list ]]; then \
        rosdep init; \
    fi \
    && rosdep update --rosdistro="${ROS_DISTRO}"

# Copy the local repository, including your modified vectornav.yaml,
# into the ROS 2 workspace.
WORKDIR ${ROS_WS}/src/vectornav_maas
COPY . .

# Install dependencies declared by package.xml files.
WORKDIR ${ROS_WS}
RUN source "/opt/ros/${ROS_DISTRO}/setup.bash" \
    && rosdep install \
        --from-paths src \
        --ignore-src \
        --rosdistro="${ROS_DISTRO}" \
        -y

# Build the ROS 2 workspace.
RUN source "/opt/ros/${ROS_DISTRO}/setup.bash" \
    && colcon build \
        --merge-install \
        --cmake-args \
            -DCMAKE_BUILD_TYPE=Release

COPY docker/ros_entrypoint.sh /ros_entrypoint.sh
RUN chmod +x /ros_entrypoint.sh

RUN printf '%s\n' \
    'source /opt/ros/jazzy/setup.bash' \
    'source /opt/vectornav_ws/install/setup.bash' \
    >> /home/ubuntu/.bashrc \
    && chown ubuntu:ubuntu /home/ubuntu/.bashrc

USER ${USERNAME}
WORKDIR /home/${USERNAME}

ENTRYPOINT ["/ros_entrypoint.sh"]
CMD ["bash"]