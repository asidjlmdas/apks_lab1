package ua.lpnu.apks.hello;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class GreeterTest {

    @Test
    void defaultsToWorld() {
        assertEquals("Hello, World!", Greeter.greet(null));
        assertEquals("Hello, World!", Greeter.greet("   "));
    }

    @Test
    void usesGivenNameWithoutOuterSpaces() {
        assertEquals("Hello, Lviv!", Greeter.greet("  Lviv "));
    }
}
