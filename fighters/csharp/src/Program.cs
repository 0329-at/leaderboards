using Arena;

var jobs = new Dictionary<string, Func<uint, int, int, uint>>
{
    ["base64"] = (seed, a, _) => Base64.Run(seed, a),
    ["bigint"] = Bigint.Run,
    ["csv"] = (seed, a, _) => Csv.Run(seed, a),
    ["dates"] = (seed, a, _) => Dates.Run(seed, a),
    ["digest"] = Digest.Run,
    ["files"] = (seed, a, _) => Files.Run(seed, a),
    ["json"] = (seed, a, _) => Json.Run(seed, a),
    ["life"] = Life.Run,
    ["lru"] = Lru.Run,
    ["markdown"] = (seed, a, _) => Markdown.Run(seed, a),
    ["matrix"] = (seed, a, _) => Matrix.Run(seed, a),
    ["mix"] = (seed, a, _) => Mix.Run(seed, a),
    ["nbody"] = (seed, a, _) => Nbody.Run(seed, a),
    ["parse"] = Parse.Run,
    ["regex"] = (seed, a, _) => Regexes.Run(seed, a),
    ["route"] = (seed, a, _) => Route.Run(seed, a),
    ["shapes"] = (seed, a, _) => Shapes.Run(seed, a),
    ["sieve"] = (seed, a, _) => Sieve.Run(seed, a),
    ["snapshots"] = (seed, a, _) => Snapshots.Run(seed, a),
    ["sort"] = (seed, a, _) => Sort.Run(seed, a),
    ["squeeze"] = (seed, a, _) => Squeeze.Run(seed, a),
    ["trees"] = Trees.Run,
    ["vm"] = (seed, a, _) => Vm.Run(seed, a),
    ["words"] = (seed, a, _) => Words.Run(seed, a),
};

while (Console.ReadLine() is { } line)
{
    var parts = line.Split(' ');
    var b = parts.Length > 3 ? int.Parse(parts[3]) : 0;
    Console.WriteLine($"{jobs[parts[0]](uint.Parse(parts[1]), int.Parse(parts[2]), b):x8}");
}
