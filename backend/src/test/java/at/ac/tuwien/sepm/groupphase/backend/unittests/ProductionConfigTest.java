package at.ac.tuwien.sepm.groupphase.backend.unittests;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.config.YamlPropertiesFactoryBean;
import org.springframework.core.io.ClassPathResource;

import java.util.Properties;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class ProductionConfigTest {

    @Test
    public void givenProdProfile_whenLoadingConfig_thenH2ConsoleIsDisabled() {
        final YamlPropertiesFactoryBean yaml = new YamlPropertiesFactoryBean();
        yaml.setResources(new ClassPathResource("application-prod.yml"));
        final Properties properties = yaml.getObject();

        assertEquals("false", String.valueOf(properties.get("spring.h2.console.enabled")));
    }
}
