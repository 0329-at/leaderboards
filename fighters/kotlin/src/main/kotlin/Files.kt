import kotlin.io.path.Path
import kotlin.io.path.deleteExisting
import kotlin.io.path.readLines
import kotlin.io.path.writeLines

fun files(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    val path = Path("chore.txt")
    path.writeLines(List(n) { dice.word() })
    val total = path.readLines().fold(0u) { total, line -> total * 31u + fnv(line) }
    path.deleteExisting()
    return total
}
