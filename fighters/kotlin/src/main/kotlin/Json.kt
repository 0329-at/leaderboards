import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

@Serializable
class Person(val id: Int, val name: String, val score: Int, val good: Boolean, val tags: List<String>)

fun json(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    val people = List(n) { id ->
        Person(id, dice.word(), (dice.roll() shr 12).toInt(), dice.roll() shr 31 == 1u, List((dice.roll() shr 30).toInt()) { dice.word() })
    }
    return Json.decodeFromString<List<Person>>(Json.encodeToString(people)).fold(0u) { total, p ->
        total * 31u + (p.id + p.name.length + p.tags.size + if (p.good) p.score else 0).toUInt()
    }
}
