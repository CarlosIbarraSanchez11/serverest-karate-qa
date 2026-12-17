@crud
Feature: Buscar usuario - GET /usuarios/{_id}

  Background:
    * url baseUrl
    * def gen = call read('classpath:helpers/data-generator.js')
    * call read('classpath:helpers/contexto.feature')
    * def usuarioSchema = read('classpath:schemas/usuario.json')
    * def errorSchema = read('classpath:schemas/error-mensaje.json')

  @smoke @positivo
  Scenario: Buscar un usuario recién creado
    * def usuario = gen.usuarioValido()
    * def id = crearUsuario(usuario)
    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == usuarioSchema
    And match response == karate.merge(usuario, { _id: id })

  @negativo
  Scenario: Buscar un _id inexistente
    Given path 'usuarios', gen.idInexistente()
    When method get
    Then status 400
    And match response == errorSchema
    And match response.message == 'Usuário não encontrado'

  @negativo
  Scenario: Buscar con un _id de formato inválido
    Given path 'usuarios', '123'
    When method get
    Then status 400
    And match response == { id: 'id deve ter exatamente 16 caracteres alfanuméricos' }
