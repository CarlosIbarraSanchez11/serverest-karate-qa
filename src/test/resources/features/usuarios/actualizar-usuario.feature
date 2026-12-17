@crud
Feature: Actualizar usuario - PUT /usuarios/{_id}

  Background:
    * url baseUrl
    * def gen = call read('classpath:helpers/data-generator.js')
    * call read('classpath:helpers/contexto.feature')
    * def errorSchema = read('classpath:schemas/error-mensaje.json')
    * def validacionSchema = read('classpath:schemas/error-validacion.json')
    * def original = gen.usuarioValido()
    * def id = crearUsuario(original)

  @smoke @positivo
  Scenario: Actualizar todos los campos de un usuario existente
    * def cambios = gen.usuarioValido()
    Given path 'usuarios', id
    And request cambios
    When method put
    Then status 200
    And match response == { message: 'Registro alterado com sucesso' }

    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == karate.merge(cambios, { _id: id })

  @positivo
  Scenario: Actualizar un usuario conservando su propio email
    * def cambios = gen.usuarioValido({ email: original.email })
    Given path 'usuarios', id
    And request cambios
    When method put
    Then status 200
    And match response == { message: 'Registro alterado com sucesso' }

    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == karate.merge(cambios, { _id: id })

  @negativo
  Scenario: Rechazar la actualización con un email registrado por otro usuario
    * def otro = gen.usuarioValido()
    * crearUsuario(otro)
    Given path 'usuarios', id
    And request gen.usuarioValido({ email: otro.email })
    When method put
    Then status 400
    And match response == errorSchema
    And match response.message == 'Este email já está sendo usado'

    # El registro original debe seguir intacto
    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == karate.merge(original, { _id: id })

  @negativo
  Scenario: Rechazar la actualización con un email de formato inválido
    Given path 'usuarios', id
    And request gen.usuarioInvalido('email', 'correo-invalido')
    When method put
    Then status 400
    And match response == validacionSchema
    And match response == { email: 'email deve ser um email válido' }

    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == karate.merge(original, { _id: id })
