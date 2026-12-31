package jobs;

public class Shapes {
    abstract static class Shape {
        int state;

        Shape(int state) {
            this.state = state;
        }

        abstract int hit(int x);
    }

    static class Adder extends Shape {
        Adder(int state) {
            super(state);
        }

        int hit(int x) {
            return (state += x) >>> 3;
        }
    }

    static class Scaler extends Shape {
        Scaler(int state) {
            super(state);
        }

        int hit(int x) {
            return (state = (state ^ x) * 31) >>> 5;
        }
    }

    static class Turner extends Shape {
        Turner(int state) {
            super(state);
        }

        int hit(int x) {
            return state = Integer.rotateLeft(state, 5) + x;
        }
    }

    static class Counter extends Shape {
        Counter(int state) {
            super(state);
        }

        int hit(int x) {
            return ++state * x;
        }
    }

    static class Mixer extends Shape {
        Mixer(int state) {
            super(state);
        }

        int hit(int x) {
            return (state = (state + x) ^ (state >>> 7)) >>> 1;
        }
    }

    public static int run(int seed, int steps) {
        var dice = new Dice(seed);
        var all = new Shape[1024];
        for (int i = 0; i < all.length; i++) {
            int x = dice.roll();
            all[i] = switch (Integer.remainderUnsigned(x, 5)) {
                case 0 -> new Adder(x);
                case 1 -> new Scaler(x);
                case 2 -> new Turner(x);
                case 3 -> new Counter(x);
                default -> new Mixer(x);
            };
        }
        int x = dice.x;
        for (int i = 0; i < steps; i++) x = Dice.next(x) ^ all[x >>> 12 & 1023].hit(x);
        for (Shape shape : all) x = x * 33 + shape.hit(1);
        return x;
    }
}
