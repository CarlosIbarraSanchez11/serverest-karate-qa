@crud
Feature: Crear usuario - POST /usuarios

  Background:
    * url baseUrl
    * def gen = call read('classpath:helpers/data-generator.js')
    * call read('classpath:helpers/contexto.feature')
    * def creadoSchema = read('classpath:schemas/usuario-creado.json')
    * def errorSchema = read('classpath:schemas/error-mensaje.json')
    * def validacionSchema = read('classpath:schemas/error-validacion.json')

  @smoke @positivo
  Scenario Outline: Crear un usuario con administrador = "<admin>"
    * def usuario = gen.usuarioValido({ administrador: '<admin>' })
    Given path 'usuarios'
    And request usuario
    When method post
    Then status 201
    * registrar(response._id)
    And match response == creadoSchema
    * def id = response._id

    # La respuesta no basta: se comprueba que el usuario quedó persistido
    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == karate.merge(usuario, { _id: id })

    Examples:
      | admin |
      | true  |
      | false |

  @negativo
  Scenario: Rechazar un correo duplicado
    * def usuario = gen.usuarioValido()
    * crearUsuario(usuario)
    Given path 'usuarios'
    And request gen.usuarioValido({ email: usuario.email })
    When method post
    Then status 400
    And match response == errorSchema
    And match response.message == 'Este email já está sendo usado'

  @negativo
  Scenario Outline: Rechazar el campo obligatorio "<campo>" vacío
    Given path 'usuarios'
    And request gen.usuarioInvalido('<campo>', '')
    When method post
    Then status 400
    And match response == validacionSchema
    And match response == { <campo>: "<mensaje>" }

    Examples:
      | campo         | mensaje                                    |
      | nome          | nome não pode ficar em branco              |
      | email         | email não pode ficar em branco             |
      | password      | password não pode ficar em branco          |
      | administrador | administrador deve ser 'true' ou 'false'   |

  @negativo
  Scenario Outline: Rechazar la ausencia del campo obligatorio "<campo>"
    Given path 'usuarios'
    And request gen.usuarioSinCampo('<campo>')
    When method post
    Then status 400
    And match response == validacionSchema
    And match response == { <campo>: '<campo> é obrigatório' }

    Examples:
      | campo         |
      | nome          |
      | email         |
      | password      |
      | administrador |

  @negativo
  Scenario Outline: Rechazar el email con formato inválido "<email>"
    Given path 'usuarios'
    And request gen.usuarioInvalido('email', '<email>')
    When method post
    Then status 400
    And match response == validacionSchema
    And match response == { email: 'email deve ser um email válido' }

    Examples:
      | email               |
      | correo-sin-arroba   |
      | usuario@            |
      | @example.com        |
      | usuario@@example.com |
