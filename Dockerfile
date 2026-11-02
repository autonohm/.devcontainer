FROM ubuntu:resolute

# using bash
SHELL ["/bin/bash", "-c"]
ENV UBUNTU_DISTRO=resolute
ENV ROS_DISTRO=lyrical
ENV USER=user
ENV UID=1000
ENV GID=1000
ENV DEBIAN_FRONTEND=noninteractive

USER root
RUN echo "installing ros lyrical" \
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
    && export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F'"' '{print $4}') \
    && curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb" \
    && sudo dpkg -i /tmp/ros2-apt-source.deb \
    && apt-get update \
    && apt-get install apt-utils \
########################################################
# Install ROS packages
    && apt-get install -q -y --no-install-recommends \
    python3-colcon-common-extensions \
    software-properties-common \
    ros-dev-tools \
    ros-$ROS_DISTRO-ros-base \
    ros-$ROS_DISTRO-rmw-cyclonedds-cpp \
    ros-$ROS_DISTRO-joy \
    ros-$ROS_DISTRO-joy-linux \
    ros-$ROS_DISTRO-diagnostic-aggregator \
    ros-$ROS_DISTRO-rviz2


# Upgrade System
RUN \
    apt-get update \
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
    && echo "source /workspace/install/setup.bash" >> "/home/$USER/.bashrc" \
    && echo "source /usr/share/colcon_argcomplete/hook/colcon-argcomplete.bash" >> "/home/$USER/.bashrc" \
# ########################################################
# Force Gazebo to use Nvidia Graphics card.
    # && echo "export __GLX_VENDOR_LIBRARY_NAME=nvidia" >> /home/$USER/.bashrc \
    # && echo "export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json" >> /home/$USER/.bashrc \
########################################################
# Clean up
    && apt-get clean

# work with user user
USER $USER
