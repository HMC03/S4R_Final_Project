# Use the official ROS 2 Humble image with Gazebo
FROM osrf/ros:humble-desktop

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=humble
ENV LINOROBOT2_BASE=4wd

# Install necessary ROS 2 packages
RUN apt update && apt install -y \
    ros-humble-xacro \
    ros-humble-gazebo-ros-pkgs \
    ros-humble-navigation2 \
    ros-humble-nav2-bringup \
    ros-humble-slam-toolbox \
    ros-humble-teleop-twist-keyboard \
    ros-humble-robot-localization \
    ros-humble-rviz2 \
    ros-humble-joint-state-publisher \
    ros-humble-joint-state-publisher-gui \
    python3-colcon-common-extensions \
    micro \
    && rm -rf /var/lib/apt/lists/*

# Create a ROS 2 workspace and clone Linorobot2 humble branch
WORKDIR /ros2_ws/src
RUN git clone -b humble https://github.com/linorobot/linorobot2.git

# Copy custom content into container
COPY worlds /ros2_ws/src/worlds
COPY maps /ros2_ws/src/maps
COPY ekf/ekf.yaml /ros2_ws/src/linorobot2/linorobot2_navigation/config/
COPY ekf/ekf.launch.py /ros2_ws/src/linorobot2/linorobot2_navigation/launch/

# Build the workspace
WORKDIR /ros2_ws
RUN /bin/bash -c "source /opt/ros/humble/setup.bash && colcon build"

# Create README.txt with usage instructions
RUN echo "Linorobot2 Simple Instructions" > /ros2_ws/README.txt && \
    echo "=============================" >> /ros2_ws/README.txt && \
    echo "1. Start Gazebo with 4WD base in Building.world:" >> /ros2_ws/README.txt && \
    echo "   ros2 launch linorobot2_gazebo gazebo.launch.py robot_base:=4wd use_sim_time:=true world:=/ros2_ws/src/worlds/Building.world" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "2. Start RViz with robot description and TF:" >> /ros2_ws/README.txt && \
    echo "   ros2 launch linorobot2_description description.launch.py rviz:=true use_sim_time:=true" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "---" >> /ros2_ws/README.txt && \
    echo "Optional(Gazebo does this): Launch EKF for Odometry Fusion:" >> /ros2_ws/README.txt && \
    echo "   ros2 launch linorobot2_navigation ekf.launch.py use_sim_time:=true" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "---" >> /ros2_ws/README.txt && \
    echo "SLAM (Map Creation)" >> /ros2_ws/README.txt && \
    echo "--------------------" >> /ros2_ws/README.txt && \
    echo "3. Start SLAM Toolbox to build a map:" >> /ros2_ws/README.txt && \
    echo "   ros2 launch slam_toolbox online_async_launch.py" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "4. Drive the robot manually using teleop (in a separate terminal):" >> /ros2_ws/README.txt && \
    echo "   ros2 run teleop_twist_keyboard teleop_twist_keyboard" >> /ros2_ws/README.txt && \
    echo "   # Explore the map fully before saving" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "5. Save the generated map:" >> /ros2_ws/README.txt && \
    echo "   ros2 run nav2_map_server map_saver_cli -f /ros2_ws/src/maps/map" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "---" >> /ros2_ws/README.txt && \
    echo "Autonomous Navigation (Using Saved Map)" >> /ros2_ws/README.txt && \
    echo "----------------------------------------" >> /ros2_ws/README.txt && \
    echo "6. TEMPORARILY publish a static transform from map to odom (required to use 'map' as the fixed frame in RViz):" >> /ros2_ws/README.txt && \
    echo "   ros2 run tf2_ros static_transform_publisher 0 0 0 0 0 0 map odom" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "7. Launch the full Nav2 stack with your saved map:" >> /ros2_ws/README.txt && \
    echo "   ros2 launch nav2_bringup bringup_launch.py map:=/ros2_ws/src/maps/map.yaml use_sim_time:=true" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "8. In RViz:" >> /ros2_ws/README.txt && \
    echo "   - Use the \"2D Pose Estimate\" tool to set the robot's rough location on the map." >> /ros2_ws/README.txt && \
    echo "   - Make sure the \"Fixed Frame\" is set to \"map\"." >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "9. In RViz:" >> /ros2_ws/README.txt && \
    echo "   - Use the \"Nav2 Goal\" (2D Nav Goal) tool to send a destination on the map." >> /ros2_ws/README.txt && \
    echo "   - Watch the robot navigate autonomously!" >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "---" >> /ros2_ws/README.txt && \
    echo "Notes:" >> /ros2_ws/README.txt && \
    echo "- Run each launch command in a separate terminal inside the container." >> /ros2_ws/README.txt && \
    echo "- Ensure Gazebo and RViz have access to your display (e.g., use \`-e DISPLAY=\$DISPLAY -v /tmp/.X11-unix:/tmp/.X11-unix\` when running the container)." >> /ros2_ws/README.txt && \
    echo "- If AMCL reports pose errors, ensure the initial pose is in the \"map\" frame and simulation time is being used." >> /ros2_ws/README.txt && \
    echo "" >> /ros2_ws/README.txt && \
    echo "Last updated: 2025-04-21" >> /ros2_ws/README.txt

# Add sourcing to ~/.bashrc
RUN echo "source /opt/ros/humble/setup.bash" >> /root/.bashrc && \
    echo "source /ros2_ws/install/setup.bash" >> /root/.bashrc

# Default command
CMD ["/bin/bash"]
