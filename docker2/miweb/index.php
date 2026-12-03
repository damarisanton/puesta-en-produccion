<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tienda de videojuegos</title>
    <style>
        table,tr,td,th{
            border:1px solid black
        }
        img{
            width: 80px;
            height: 80px;
        }
    </style>
</head>
<body>
    <h1>VIDEOJUEGOS</h1>
<?php
    $bd_usuario = $_ENV["BBDD_USUARIO"];
    $bd_password = $_ENV["BBDD_CLAVE"];
    try {
        $dsn = $_ENV["BBDD_CADENA_CONEXION"];
        $dbh = new PDO($dsn, $bd_usuario, $bd_password);
        $dbh->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    } catch (PDOException $e) {
        echo $e->getMessage();
    }
    echo "<table>";
    echo "<tr><th>IMAGEN</th><th>NOMBRE</th><th>DESCRIPCION</th></tr>";
    try {
        $consulta = "SELECT * FROM Productos";
        $query = $dbh->prepare($consulta);
        $query->execute();
        $results = $query->fetchAll(PDO::FETCH_OBJ);
        foreach ($results as $result) {
            echo "<tr><td><img src='" . $result->foto . "'></td><td>" . $result->nombre . "</td><td>" . $result->descripcion . "</td></tr>";
        }
    } catch (PDOException $e) { }
    echo "</table>";
?>
</body>
</html>
