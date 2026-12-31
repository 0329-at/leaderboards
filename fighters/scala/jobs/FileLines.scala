package jobs

import java.nio.file.{Files, Path}
import scala.jdk.CollectionConverters.*

object FileLines:
  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val path = Path.of("chore.txt")
    Files.write(path, Seq.fill(n)(dice.word()).asJava)
    val lines = Files.readAllLines(path).asScala
    Files.delete(path)
    Dice.fold(lines.map(Dice.fnv))
