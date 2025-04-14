# Use the official ROS 2 Humble image with Gazebo
FROM osrf/ros:humble-desktop

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=humble

# Update and install necessary ROS 2 packages
RUN apt update && apt install -y \
    nano \
    ros-humble-xacro \  
    ros-humble-navigation2 \  
    ros-humble-slam-toolbox \  
    ros-humble-teleop-twist-keyboard \  
    ros-humble-gazebo-ros-pkgs \  
    ros-humble-gazebo-ros2-control \  
    ros-humble-ros2-control \  
    ros-humble-joint-state-publisher-gui \  
    ros-humble-robot-localization \  
    ros-humble-rviz2 \  
    ros-humble-tf2-tools \  
    ros-humble-diff-drive-controller \  
    ros-humble-joint-state-publisher \  
    ros-humble-robot-state-publisher \  
    ros-humble-ros2launch \  
    ros-humble-rqt \  
    python3-colcon-common-extensions \  
    && rm -rf /var/lib/apt/lists/*
# Create a ROS 2 workspace and clone Linorobot2
WORKDIR /ros2_ws/src
RUN git clone https://github.com/linorobot/linorobot2.git

# Build the workspace
WORKDIR /ros2_ws
RUN /bin/bash -c "source /opt/ros/humble/setup.bash && colcon build"

# Source the environment automatically
RUN echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
RUN echo "source /ros2_ws/install/setup.bash" >> ~/.bashrc

# Set the default command to start a bash session
CMD ["/bin/bash"]
