@crud
Feature: Eliminar usuario - DELETE /usuarios/{_id}

  Background:
    * url baseUrl
    * def gen = call read('classpath:helpers/data-generator.js')
    * call read('classpath:helpers/contexto.feature')
    * def errorSchema = read('classpath:schemas/error-mensaje.json')

  @smoke @positivo
  Scenario: Eliminar un usuario existente y verificar que ya no existe
    * def id = crearUsuario(gen.usuarioValido())
    Given path 'usuarios', id
    When method delete
    Then status 200
    And match response == { message: 'Registro excluído com sucesso' }

    Given path 'usuarios', id
    When method get
    Then status 400
    And match response == errorSchema
    And match response.message == 'Usuário não encontrado'

  @negativo
  Scenario: Eliminar un _id inexistente
    Given path 'usuarios', gen.idInexistente()
    When method delete
    Then status 200
    And match response == { message: 'Nenhum registro excluído' }
