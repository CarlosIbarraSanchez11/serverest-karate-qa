@ignore
Feature: Helper - crear un usuario como precondición

  Scenario:
    Given url baseUrl
    And path 'usuarios'
    And request payload
    When method post
    Then status 201
    * def id = response._id
