@ignore
Feature: Helper - eliminar un usuario (teardown)

  Scenario:
    Given url baseUrl
    And path 'usuarios', id
    When method delete
    Then status 200
