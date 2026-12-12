<?php
// index.php - place in the same folder as the images
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

$baseUrl = 'https://og.ex.in.rs/res/';
$dir     = __DIR__;

$files = glob($dir . '/*.{jpg,jpeg,png,gif,webp,JPG,JPEG,PNG}', GLOB_BRACE);
natsort($files);

$groups = [];
foreach ($files as $path) {
    $name = basename($path);
    $key  = explode('_', $name, 2)[0];
    $groups[$key][] = $baseUrl . $name;
}

$groups = array_values($groups);
shuffle($groups); // randomize the order of lines, items inside each line stay together and in order

echo json_encode($groups, JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);