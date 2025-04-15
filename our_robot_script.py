''' We will add our mapping, naviagation, and statemachine here. Right now this file is just a node that pulishes Twist messages to cmd/vel that enables our bot to move withing Gazebo'''

import rclpy
from rclpy.node import Node
from geometry_msgs.msg import Twist
import time

class SimpleAutoDrive(Node):
    def __init__(self):
        super().__init__('simple_auto_drive')
        self.publisher = self.create_publisher(Twist, '/cmd_vel', 10)

    def move(self, linear_x=0.0, linear_y=0.0, angular_z=0.0, duration=3):
        twist = Twist()
        twist.linear.x = linear_x
        twist.linear.y = linear_y
        twist.angular.z = angular_z

        self.get_logger().info(
            f"Moving: linear_x={linear_x}, linear_y={linear_y}, angular_z={angular_z} for {duration}s"
        )
        start_time = time.time()
        while time.time() - start_time < duration:
            self.publisher.publish(twist)
            time.sleep(0.1)

        # Stop
        self.publisher.publish(Twist())
        time.sleep(0.5)

    def run_sequence(self):         #make sure all of the velocities are input as floats
        self.move(0.2, 0.0, 0.0)   # Forward
        self.move(-0.2, 0.0, 0.0)  # Backward
        self.move(0.0, 0.0, 0.5)   # Rotate counter-clockwise
        self.move(0.0, 0.0, -0.5)  # Rotate clockwise
        self.move(2.0, 0,0, 2.0)   # Make a pretty quick arc

def main(args=None):
    rclpy.init(args=args)
    node = SimpleAutoDrive()
    node.run_sequence()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
