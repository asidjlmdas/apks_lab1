package ua.lpnu.apks.hello;

/**
 * Формує текст привітання.
 *
 * <p>Логіку винесено з {@code main}, щоб її можна було перевірити юніт-тестом
 * без запуску програми.
 */
public final class Greeter {

    private Greeter() {
        // утилітарний клас
    }

    /**
     * @param name ім'я адресата; {@code null} або порожній рядок замінюється на {@code World}
     * @return рядок виду {@code Hello, <name>!}
     */
    public static String greet(String name) {
        String who = (name == null || name.isBlank()) ? "World" : name.strip();
        return "Hello, " + who + "!";
    }
}
