package ua.lpnu.apks.hello;

/** Проста тестована функція для демонстрації юніт-тестування. */
public final class Arithmetic {

    private Arithmetic() {
        // утилітарний клас
    }

    /**
     * Додає два цілих числа.
     *
     * @throws ArithmeticException якщо результат не вміщується в {@code int}
     */
    public static int add(int a, int b) {
        return Math.addExact(a, b);
    }
}
