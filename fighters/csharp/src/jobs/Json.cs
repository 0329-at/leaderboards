using System.Text.Json;
using System.Text.Json.Serialization;

namespace Arena;

public record Person(uint Id, string Name, uint Score, bool Good, List<string> Tags);

[JsonSerializable(typeof(Person[]))]
partial class PeopleContext : JsonSerializerContext;

public static class Json
{
    static Person Someone(Dice dice, uint id)
    {
        var name = dice.Word();
        var score = dice.Roll() >> 12;
        var good = dice.Roll() >> 31 == 1;
        var tags = new List<string>();
        for (var k = dice.Roll() >> 30; k > 0; k--) tags.Add(dice.Word());
        return new(id, name, score, good, tags);
    }

    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        var people = new Person[n];
        for (var i = 0; i < n; i++) people[i] = Someone(dice, (uint)i);
        var text = JsonSerializer.Serialize(people, PeopleContext.Default.PersonArray);
        var total = 0u;
        foreach (var p in JsonSerializer.Deserialize(text, PeopleContext.Default.PersonArray)!)
            total = total * 31 + p.Id + (uint)p.Name.Length + (uint)p.Tags.Count + (p.Good ? p.Score : 0);
        return total;
    }
}
