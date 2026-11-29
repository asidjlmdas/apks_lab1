package ua.lpnu.apks.hello;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.io.ByteArrayOutputStream;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;

class HelloAppTest {

    private static String runMain(String... args) {
        PrintStream original = System.out;
        ByteArrayOutputStream buffer = new ByteArrayOutputStream();
        try {
            System.setOut(new PrintStream(buffer, true, StandardCharsets.UTF_8));
            HelloApp.main(args);
        } finally {
            System.setOut(original);
        }
        return buffer.toString(StandardCharsets.UTF_8).strip();
    }

    @Test
    void printsHelloWorldWithoutArguments() {
        assertEquals("Hello, World!", runMain());
    }

    @Test
    void printsNameFromFirstArgument() {
        assertEquals("Hello, APKS!", runMain("APKS"));
    }
}
