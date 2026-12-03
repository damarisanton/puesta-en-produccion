CREATE TABLE Productos(
  idProducto serial PRIMARY KEY,
  nombre varchar(100) NOT NULL,
  descripcion varchar(500) NOT NULL,
  foto varchar(100) NOT NULL
) ;
INSERT INTO Productos (idProducto, nombre, descripcion, foto) VALUES
(1, 'Grand Theft Auto VI', 'Acción en mundo abierto ambientada en el estado de Leonida', 'gta.jpg'),
(2, 'The Last of Us', 'Aventura de supervivencia en un mundo postapocalíptico', 'last.jpg'),
(3, 'Harry Potter', 'Aventura de magia en el colegio Hogwarts', 'potter.jpg');
