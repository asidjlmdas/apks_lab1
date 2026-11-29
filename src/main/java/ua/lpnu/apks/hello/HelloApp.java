package ua.lpnu.apks.hello;

/** Точка входу: друкує привітання. Необов'язковий перший аргумент - ім'я. */
public final class HelloApp {

    private HelloApp() {
        // не створюється
    }

    public static void main(String[] args) {
        String name = args.length > 0 ? args[0] : null;
        System.out.println(Greeter.greet(name));
    }
}
