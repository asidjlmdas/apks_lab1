package ua.lpnu.apks.hello;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

class ArithmeticTest {

    /** Обов'язковий тест із завдання: звичайне додавання. */
    @Test
    @DisplayName("BasicAddition: 2 + 3 = 5")
    void BasicAddition() {
        assertEquals(5, Arithmetic.add(2, 3));
    }

    @ParameterizedTest(name = "{0} + {1} = {2}")
    @CsvSource({
        "0, 0, 0",
        "-4, 4, 0",
        "-7, -5, -12",
        "1000000, 2000000, 3000000"
    })
    void addsDifferentSigns(int a, int b, int expected) {
        assertEquals(expected, Arithmetic.add(a, b));
    }

    @Test
    void overflowIsReported() {
        assertThrows(ArithmeticException.class, () -> Arithmetic.add(Integer.MAX_VALUE, 1));
    }
}
