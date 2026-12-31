import jobs.*
import scala.io.StdIn

val JOBS = Map[String, (Int, Int, Int) => Int](
  "base64" -> ((seed, n, _) => Base64s.run(seed, n)),
  "bigint" -> Bigint.run,
  "csv" -> ((seed, n, _) => Csv.run(seed, n)),
  "dates" -> ((seed, n, _) => Dates.run(seed, n)),
  "digest" -> Digest.run,
  "files" -> ((seed, n, _) => FileLines.run(seed, n)),
  "json" -> ((seed, n, _) => Json.run(seed, n)),
  "life" -> Life.run,
  "lru" -> Lru.run,
  "markdown" -> ((seed, blocks, _) => Markdown.run(seed, blocks)),
  "matrix" -> ((seed, n, _) => Matrix.run(seed, n)),
  "mix" -> ((seed, steps, _) => Mix.run(seed, steps)),
  "nbody" -> ((seed, steps, _) => Nbody.run(seed, steps)),
  "parse" -> Parse.run,
  "regex" -> ((seed, n, _) => Regex.run(seed, n)),
  "route" -> ((seed, n, _) => Route.run(seed, n)),
  "shapes" -> ((seed, steps, _) => Shapes.run(seed, steps)),
  "sieve" -> ((seed, n, _) => Sieve.run(seed, n)),
  "snapshots" -> ((seed, n, _) => Snapshots.run(seed, n)),
  "sort" -> ((seed, n, _) => Sort.run(seed, n)),
  "squeeze" -> ((seed, n, _) => Squeeze.run(seed, n)),
  "trees" -> Trees.run,
  "vm" -> ((seed, loops, _) => Vm.run(seed, loops)),
  "words" -> ((seed, n, _) => Words.run(seed, n))
)

@main def main(): Unit =
  for line <- Iterator.continually(StdIn.readLine()).takeWhile(_ != null) do
    val job +: sizes = line.split(" ").toSeq: @unchecked
    val Seq(seed, a, b) = sizes.map(Integer.parseUnsignedInt).padTo(3, 0): @unchecked
    println(f"${JOBS(job)(seed, a, b)}%08x")
