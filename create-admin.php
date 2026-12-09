<?php
// Run only from a trusted terminal: php create-admin.php
if (PHP_SAPI !== 'cli') { http_response_code(404); exit; }
require __DIR__.'/config/database.php';
echo 'Admin username (4+ chars): ';
$username=trim((string)fgets(STDIN));
echo 'Strong password (12+ chars): ';
$hidden=false;
if (DIRECTORY_SEPARATOR==='/' && function_exists('shell_exec')) { @shell_exec('stty -echo'); $hidden=true; }
$password=trim((string)fgets(STDIN));
if($hidden){@shell_exec('stty echo');echo PHP_EOL;}
if(!preg_match('/^[a-zA-Z0-9_.-]{4,100}$/',$username)||strlen($password)<12){fwrite(STDERR,"Invalid username or password; use a password of at least 12 characters.\n");exit(1);}
$stmt=$pdo->prepare('INSERT INTO admins(username,password_hash,role) VALUES(?,?,?)');
try{$stmt->execute([$username,password_hash($password,PASSWORD_DEFAULT),'owner']);echo "Owner account created. Remove this script from the public web root if you uploaded it.\n";}catch(Throwable $e){fwrite(STDERR,"Could not create account; the username may already exist.\n");exit(1);}
