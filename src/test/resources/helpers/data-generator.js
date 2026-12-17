function fn() {
  var UUID = Java.type('java.util.UUID');
  var uuid = function () { return UUID.randomUUID().toString().replace(/-/g, ''); };
  var pick = function (list) { return list[Math.floor(Math.random() * list.length)]; };

  var gen = {};

  gen.nombre = function () {
    var nombres = ['Ana', 'Carlos', 'Lucia', 'Mateo', 'Sofia', 'Diego', 'Valeria', 'Javier'];
    var apellidos = ['Silva', 'Garcia', 'Souza', 'Torres', 'Oliveira', 'Rojas', 'Costa', 'Vargas'];
    return pick(nombres) + ' ' + pick(apellidos) + ' ' + uuid().substring(0, 8);
  };

  gen.email = function () {
    return 'qa.karate.' + Date.now() + '.' + uuid() + '@example.com';
  };

  gen.password = function () {
    return 'Pw!' + uuid().substring(0, 12);
  };

  // 16 caracteres alfanuméricos: formato de _id válido para ServeRest, pero inexistente.
  gen.idInexistente = function () {
    return uuid().substring(0, 16);
  };

  gen.usuarioValido = function (overrides) {
    var user = {
      nome: gen.nombre(),
      email: gen.email(),
      password: gen.password(),
      administrador: pick(['true', 'false'])
    };
    var extra = overrides || {};
    for (var k in extra) user[k] = extra[k];
    return user;
  };

  // Payload válido salvo por un único campo alterado.
  gen.usuarioInvalido = function (campo, valor) {
    var user = gen.usuarioValido();
    user[campo] = valor;
    return user;
  };

  gen.usuarioSinCampo = function (campo) {
    var user = gen.usuarioValido();
    delete user[campo];
    return user;
  };

  return gen;
}
