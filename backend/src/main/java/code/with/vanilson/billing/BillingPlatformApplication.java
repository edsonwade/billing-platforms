/**
 * Author: vanilson muhongo
 * Date:08/03/2026
 * Time:14:45
 * Version:1
 */

package code.with.vanilson.billing;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;
import org.springframework.kafka.annotation.EnableKafka;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableCaching
@EnableScheduling
@EnableKafka
@EnableJpaAuditing
public class BillingPlatformApplication {
    public static void main(String[] args) {
        SpringApplication.run(BillingPlatformApplication.class, args);
    }
}
