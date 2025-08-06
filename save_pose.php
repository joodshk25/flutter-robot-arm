<?php
$conn = new mysqli("localhost", "root", "", "robot_arm");
$stmt = $conn->prepare("INSERT INTO poses (motor1, motor2, motor3, motor4) VALUES (?, ?, ?, ?)");
$stmt->bind_param("iiii", $_POST['motor1'], $_POST['motor2'], $_POST['motor3'], $_POST['motor4']);
$stmt->execute();
echo "Saved";
$conn->close();
?>