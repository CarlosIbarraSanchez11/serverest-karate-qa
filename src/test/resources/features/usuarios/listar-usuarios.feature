@crud
Feature: Listar usuarios - GET /usuarios

  Background:
    * url baseUrl
    * def gen = call read('classpath:helpers/data-generator.js')
    * call read('classpath:helpers/contexto.feature')
    * def usuarioSchema = read('classpath:schemas/usuario.json')
    * def listaSchema = read('classpath:schemas/lista-usuarios.json')

  @smoke @positivo
  Scenario: Listar todos los usuarios y validar el contrato
    Given path 'usuarios'
    When method get
    Then status 200
    And match response == listaSchema
    And match each response.usuarios == usuarioSchema
    And match response.quantidade == response.usuarios.length

  @positivo
  Scenario: Filtrar por nome
    * def usuario = gen.usuarioValido()
    * def id = crearUsuario(usuario)
    Given path 'usuarios'
    And param nome = usuario.nome
    When method get
    Then status 200
    And match response == { quantidade: 1, usuarios: '#array' }
    And match response.usuarios[0] == karate.merge(usuario, { _id: id })

  @positivo
  Scenario: Filtrar por email
    * def usuario = gen.usuarioValido()
    * def id = crearUsuario(usuario)
    Given path 'usuarios'
    And param email = usuario.email
    When method get
    Then status 200
    And match response == { quantidade: 1, usuarios: '#array' }
    And match response.usuarios[0] == karate.merge(usuario, { _id: id })

  @negativo
  Scenario: Filtrar por un email no registrado devuelve una lista vacía
    Given path 'usuarios'
    And param email = gen.email()
    When method get
    Then status 200
    And match response == { quantidade: 0, usuarios: [] }
