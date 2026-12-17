# ServeRest · Automatización de pruebas API con Karate DSL

Suite de pruebas automatizadas para el CRUD del endpoint `/usuarios` de [ServeRest](https://serverest.dev/), desarrollada como solución al **Reto de Automatización QA - BackEnd**.

**Stack:** Java 17+ · Maven · Karate DSL 1.5.2 (`io.karatelabs:karate-junit5`) · JUnit 5 · GitHub Actions

## Requisitos previos

- JDK 17 o superior (`java -version`)
- Maven 3.8 o superior en el `PATH` (`mvn -version`)
- Conexión a internet (las pruebas corren contra `https://serverest.dev`)

## Estructura del proyecto

```text
serverest-karate-qa/
├── .github/workflows/karate-ci.yml        # Pipeline de CI
├── pom.xml
├── README.md
├── ESTRATEGIA_QA.md
└── src/test/
    ├── java/usuarios/
    │   └── UsersRunnerTest.java           # Runner JUnit 5 (ejecución paralela)
    └── resources/
        ├── karate-config.js               # baseUrl, timeouts, headers
        ├── logback-test.xml               # Nivel de log en consola
        ├── features/usuarios/
        │   ├── listar-usuarios.feature    # GET    /usuarios
        │   ├── crear-usuario.feature      # POST   /usuarios
        │   ├── buscar-usuario.feature     # GET    /usuarios/{_id}
        │   ├── actualizar-usuario.feature # PUT    /usuarios/{_id}
        │   └── eliminar-usuario.feature   # DELETE /usuarios/{_id}
        ├── helpers/
        │   ├── data-generator.js          # Factory de datos y payloads
        │   ├── contexto.feature           # Registro de usuarios creados + teardown
        │   ├── crear-usuario.feature      # Precondición reutilizable
        │   └── eliminar-usuario.feature   # Limpieza reutilizable
        └── schemas/
            ├── lista-usuarios.json
            ├── usuario.json
            ├── usuario-creado.json
            ├── error-mensaje.json         # 400 de negocio: { message }
            └── error-validacion.json      # 400 de validación: { <campo>: <error> }
```

## Ejecución

Desde la raíz del proyecto:

| Objetivo | Comando | Escenarios |
|---|---|---|
| Suite completa | `mvn clean test` | 28 |
| Smoke | `mvn clean test "-Dkarate.options=--tags @smoke"` | 6 |
| Casos positivos | `mvn clean test "-Dkarate.options=--tags @positivo"` | 9 |
| Casos negativos | `mvn clean test "-Dkarate.options=--tags @negativo"` | 19 |
| Todo el CRUD por tag | `mvn clean test "-Dkarate.options=--tags @crud"` | 28 |
| Cambiar nº de hilos (por defecto 5) | `mvn clean test "-Dthreads=2"` | 28 |

Las comillas permiten usar los mismos comandos en PowerShell, cmd y bash.

## Reporte HTML

Al terminar la ejecución se genera en:

```text
target/karate-reports/karate-summary.html
```

Para abrirlo:

- **Windows (PowerShell):** `start target/karate-reports/karate-summary.html`
- **macOS:** `open target/karate-reports/karate-summary.html`
- **Linux:** `xdg-open target/karate-reports/karate-summary.html`

## Cobertura

| Operación | Positivos | Negativos |
|---|---|---|
| `GET /usuarios` | Listado + contrato, filtro por `nome`, filtro por `email` | Filtro sin coincidencias |
| `POST /usuarios` | `201` con `administrador` `"true"` y `"false"`, verificando persistencia | Email duplicado, 4 campos vacíos, 4 campos ausentes, 4 formatos de email inválidos |
| `GET /usuarios/{_id}` | Usuario recién creado + contrato | `_id` inexistente, `_id` con formato inválido |
| `PUT /usuarios/{_id}` | Actualización completa, actualización conservando el propio email | Email de otro usuario, email con formato inválido |
| `DELETE /usuarios/{_id}` | Eliminación + verificación posterior | `_id` inexistente (`200` `Nenhum registro excluído`) |

## Integración continua

`.github/workflows/karate-ci.yml` ejecuta `mvn test` en cada `push` y `pull_request` hacia `main`, y publica `target/karate-reports` como artifact `karate-reports`, incluso si hay pruebas fallidas.

La estrategia y las decisiones técnicas están en [ESTRATEGIA_QA.md](ESTRATEGIA_QA.md).
