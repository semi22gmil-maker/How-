<?php
require_once __DIR__.'/includes/functions.php';
if($_SERVER['REQUEST_METHOD']==='POST'){verify_csrf();if(in_array($_POST['currency']??'', ['YER','USD','SAR'],true))$_SESSION['display_currency']=$_POST['currency'];}
$ref=$_SERVER['HTTP_REFERER']??'index.php';$path=parse_url($ref,PHP_URL_PATH)??'/index.php';$query=parse_url($ref,PHP_URL_QUERY);if(!str_starts_with($path,'/')||str_starts_with($path,'//'))$path='/index.php';redirect($path.($query?'?'.$query:''));
