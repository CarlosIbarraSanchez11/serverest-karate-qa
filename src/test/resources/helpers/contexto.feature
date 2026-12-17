@ignore
Feature: Contexto compartido: fábrica de usuarios y limpieza

  Scenario:
    * def creados = {}
    * def registrar = function(id){ creados[id] = true }
    * def crearUsuario =
      """
      function(payload) {
        var res = karate.call('classpath:helpers/crear-usuario.feature', { payload: payload });
        creados[res.id] = true;
        return res.id;
      }
      """
    * configure afterScenario =
      """
      function() {
        var ids = karate.keysOf(karate.get('creados'));
        for (var i = 0; i < ids.length; i++) {
          karate.call('classpath:helpers/eliminar-usuario.feature', { id: ids[i] });
        }
      }
      """
