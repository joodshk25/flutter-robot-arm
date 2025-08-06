<?php
$host = "localhost";
$user = "root";
$password = "";
$db = "robot_arm";
$conn = new mysqli($host, $user, $password, $db);
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}
$sql = "UPDATE poses SET status = 0";
if ($conn->query($sql) === TRUE) {
    echo "Status updated.";
} else {
    echo "Error: " . $conn->error;
}
$conn->close();
?>