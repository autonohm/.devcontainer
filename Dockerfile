FROM ubuntu:focal

# using bash
SHELL ["/bin/bash", "-c"]
ENV UBUNTU_DISTRO=focal
ENV ROS_DISTRO=noetic
ENV USER=user
ENV UID=1000
ENV GID=1000
ENV DEBIAN_FRONTEND=noninteractive

USER root
RUN echo "installing ros noetic" \
    && apt-get update \
    && apt-get install -q -y --no-install-recommends \
        apt-utils \
        software-properties-common \
        nano \
        curl \
        gnupg \
        git \
        build-essential \
        sudo \
        iproute2 \
        net-tools \
        wget \
        ssh\
    && add-apt-repository universe \
    && apt-get update \
########################################################
# Install ROS
## Get package archive key and ROS source list entry.
    && sudo sh -c 'echo "deb http://packages.ros.org/ros/ubuntu $(lsb_release -sc) main" > /etc/apt/sources.list.d/ros-latest.list' \
    && curl -s https://raw.githubusercontent.com/ros/rosdistro/master/ros.asc | sudo apt-key add - \
    && apt-get update \
########################################################
# Install ROS packages
    && apt-get install -q -y --no-install-recommends \
    software-properties-common \
    ros-dev-tools \
    ros-$ROS_DISTRO-ros-base \
    ros-$ROS_DISTRO-joy \
    ros-$ROS_DISTRO-rviz \
    python3-rosdep \
    python3-rosinstall \
    python3-rosinstall-generator \
    python3-wstool \
    build-essential \
    python3-catkin-tools \
    python3-osrf-pycommon


# Upgrade System
RUN echo "upgrade System"\
    && apt-get update \
    && apt-get -y upgrade

# write source commands to .bashrc -> no need to source afterwards; also create user with the UID provided to grant RW permission to files
RUN set -eux \
    && existing_user="$(getent passwd "$UID" | cut -d: -f1 || true)" \
    && if [ -n "$existing_user" ]; then \
        userdel --remove "$existing_user" || userdel "$existing_user"; \
    fi \
    && existing_group="$(getent group "$GID" | cut -d: -f1 || true)" \
    && if [ -n "$existing_group" ]; then \
        groupdel "$existing_group"; \
    fi \
    && groupadd --gid "$GID" "$USER" \
    && useradd --uid "$UID" --gid "$GID" \
        --create-home --shell /bin/bash "$USER" \
    && usermod --append --groups sudo "$USER" \
    && echo "$USER ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/$USER" \
    && chmod 0440 "/etc/sudoers.d/$USER" \
# bashrc entries:
    && echo "source /opt/ros/$ROS_DISTRO/setup.bash" >> "/home/$USER/.bashrc" \
    && echo "source /workspace/devel/setup.bash" >> "/home/$USER/.bashrc" \
# ########################################################
# Force Gazebo to use Nvidia Graphics card.
    # && echo "export __GLX_VENDOR_LIBRARY_NAME=nvidia" >> /home/$USER/.bashrc \
    # && echo "export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json" >> /home/$USER/.bashrc \
########################################################
# Clean up
    && apt-get clean

# work with user user
USER $USER
