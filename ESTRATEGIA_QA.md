# Estrategia de automatización QA

## 1. Alcance

Pruebas funcionales y de contrato del CRUD `/usuarios` de ServeRest (`https://serverest.dev`). Quedan fuera de alcance: login, productos, carritos, rendimiento y seguridad.

## 2. Posición en la pirámide de pruebas

```text
            /  E2E / UI  \          Pocas, lentas, frágiles
           /--------------\
          /  API/Servicio  \   <--  ESTA SUITE
         /------------------\
        /     Unitarias      \      Responsabilidad de desarrollo
       /----------------------\
```

La capa de API valida reglas de negocio (unicidad de email, campos obligatorios), códigos HTTP y contratos sin depender de una interfaz gráfica. La suite completa tarda alrededor de 10-15 segundos, por lo que puede correr en cada push y pull request.

## 3. Diseño de casos

- **Partición de equivalencia:** valores válidos e inválidos por campo; `administrador` en sus dos valores permitidos.
- **Casos límite y de validación:** campo vacío frente a campo ausente (ServeRest responde mensajes distintos); `_id` inexistente frente a `_id` mal formado.
- **Reglas de negocio:** unicidad de email en alta y en actualización, incluido el caso de conservar el propio email.
- **Verificación de estado:** tras crear, actualizar o eliminar se hace un `GET`; tras un `PUT` rechazado se comprueba que el registro no cambió. Un código HTTP correcto no basta.

## 4. Patrones aplicados

| Patrón | Implementación | Beneficio |
|---|---|---|
| Helper / Factory | `helpers/data-generator.js` construye payloads válidos, inválidos o incompletos | Un único punto de cambio para los datos |
| Data-Driven | `Scenario Outline` + `Examples` | Nuevos casos se agregan como filas, sin duplicar pasos |
| Schema Validation | `schemas/*.json` con `#string`, `#regex`, `#array`, `#number` | Detecta cambios de contrato |
| Separación por endpoint | Un `.feature` por operación CRUD | Localización rápida de fallos |
| Precondiciones reutilizables | `helpers/crear-usuario.feature` vía `crearUsuario(payload)` | Los escenarios se centran en lo que prueban |
| Limpieza de datos | `helpers/contexto.feature` registra cada `_id` creado y lo elimina en `afterScenario` | El teardown corre también cuando el escenario falla |

## 5. Independencia y paralelismo

ServeRest es un entorno público y compartido, así que:

- Cada escenario crea sus propios datos; ninguno depende de otro ni del orden de ejecución.
- Los emails combinan timestamp y UUID (`qa.karate.<timestamp>.<uuid>@example.com`), lo que evita colisiones entre hilos y permite identificar los datos de la suite.
- No se hacen aserciones sobre el total global de usuarios, que cambia por acción de terceros; solo sobre la coherencia `quantidade == usuarios.length` y sobre datos propios.
- Se ejecuta con 5 hilos por defecto, configurable con `-Dthreads=N`.

## 6. Comportamientos observados de la API

- `DELETE` sobre un `_id` inexistente responde `200` con `Nenhum registro excluído` (idempotente), no `404`.
- `GET` sobre un `_id` inexistente responde `400` con `Usuário não encontrado`, no `404`.
- Un `_id` que no tiene 16 caracteres alfanuméricos falla en la validación de formato (`{ "id": ... }`), antes de la búsqueda.
- Los `400` tienen dos contratos: `{ "message": ... }` para reglas de negocio y `{ "<campo>": ... }` para errores de validación. Por eso existen dos esquemas de error.
- `GET /usuarios` expone el campo `password` en texto plano. La suite valida el contrato actual, pero en un producto real esto se reportaría como **hallazgo de seguridad**.

## 7. Riesgos

- **Dependencia de un servicio externo:** una caída o lentitud de `serverest.dev` hace fallar el pipeline sin que exista una regresión.
- **Ejecución interrumpida:** si el proceso se mata antes del `afterScenario`, pueden quedar usuarios de prueba; se reconocen por el prefijo `qa.karate.`.
