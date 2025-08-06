<?php
$conn = new mysqli("localhost", "root", "", "robot_arm");
$stmt = $conn->prepare("DELETE FROM poses WHERE id=?");
$stmt->bind_param("i", $_POST['id']);
$stmt->execute();
echo "Deleted";
$conn->close();
?>