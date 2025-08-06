<?php
$conn = new mysqli("localhost", "root", "", "robot_arm");
$conn->query("UPDATE poses SET status=0");
$stmt = $conn->prepare("UPDATE poses SET status=1 WHERE id=?");
$stmt->bind_param("i", $_POST['id']);
$stmt->execute();
echo "Pose set to run.";
$conn->close();
?>