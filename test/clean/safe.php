<?php
$stmt = $db->prepare("SELECT * FROM users WHERE id = ?");
echo htmlspecialchars($_GET["name"]);
