package usuarios;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class UsersRunnerTest {

    @Test
    void ejecutarPruebasEnParalelo() {
        int threads = Integer.getInteger("karate.threads", 5);
        Results results = Runner.path("classpath:features/usuarios")
                .outputHtmlReport(true)
                .outputJunitXml(true)
                .backupReportDir(false)
                .parallel(threads);
        assertTrue(results.getScenariosTotal() > 0, "No se ejecutó ningún escenario: revisa el filtro de tags");
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
