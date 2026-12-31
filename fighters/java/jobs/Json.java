package jobs;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.ArrayList;
import java.util.List;

public class Json {
    static final ObjectMapper MAPPER = new ObjectMapper();

    record Person(int id, String name, int score, boolean good, List<String> tags) {}

    static Person person(Dice dice, int id) {
        String name = dice.word();
        int score = dice.roll() >>> 12;
        boolean good = dice.roll() >>> 31 == 1;
        var tags = new ArrayList<String>();
        for (int k = dice.roll() >>> 30; k > 0; k--) tags.add(dice.word());
        return new Person(id, name, score, good, tags);
    }

    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        var people = new Person[n];
        for (int id = 0; id < n; id++) people[id] = person(dice, id);
        try {
            int total = 0;
            for (Person p : MAPPER.readValue(MAPPER.writeValueAsString(people), Person[].class)) {
                total = total * 31 + p.id + p.name.length() + p.tags.size() + (p.good ? p.score : 0);
            }
            return total;
        } catch (JsonProcessingException e) {
            throw new IllegalStateException(e);
        }
    }
}
