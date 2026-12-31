package jobs;

import java.nio.charset.StandardCharsets;

final class Dice {
    int x;

    Dice(int seed) {
        x = seed;
    }

    static int next(int x) {
        return x * 1664525 + 1013904223;
    }

    int roll() {
        return x = next(x);
    }

    String word() {
        var text = new StringBuilder();
        for (int k = 3 + (roll() >>> 30); k > 0; k--) text.append((char) ('a' + (roll() >>> 24 & 15)));
        return text.toString();
    }

    byte[] bytes(int n) {
        byte[] data = new byte[n];
        for (int i = 0; i < n; i++) data[i] = (byte) (roll() >>> 24);
        return data;
    }

    static int fnv(byte[] data) {
        int h = (int) 2166136261L;
        for (byte b : data) h = (h ^ b & 255) * 16777619;
        return h;
    }

    static int fnv(String text) {
        return fnv(text.getBytes(StandardCharsets.UTF_8));
    }
}
