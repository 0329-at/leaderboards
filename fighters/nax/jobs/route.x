mod jobs

type road_t = struct {
    num to
    num cost
}

type stop_t = struct {
    num place
    num next
}

fn route(num dice, num n, num _):num {
    var roads = room<road_t>(road_t{}, (n * 5))
    for i in 0..(n * 5) {
        roads[i] = i % 5 < 4 ? (road_t{to: dice.roll() % n, cost: 1 + (dice.roll() >> 24)}) : (road_t{to: (i / 5 + 1) % n, cost: 200})
    }
    var best = room<num>(0xffffffff, n)
    best[0] = 0
    // The queue: a road costs 256 at most, so a ring of that many lists has one for every distance that can be waiting.
    var stops = room<stop_t>(stop_t{}, 1)
    [num;512] ring = []
    ring[0] = 1
    stops.push(stop_t{})
    num far = 0
    for num empty = 0; empty < 512; empty += 1 {
        for ring[far & 511] != 0 {
            empty = 0
            var stop = stops[ring[far & 511]]
            ring[far & 511] = stop.next
            if best[stop.place] == far {
                for i in (stop.place * 5)..(stop.place * 5 + 5) {
                    var road = roads[i]
                    num there = far + road.cost
                    if there < best[road.to] {
                        best[road.to] = there
                        stops.push(stop_t{place: road.to, next: ring[there & 511]})
                        ring[there & 511] = stops.len() as num - 1
                    }
                }
            }
        }
        far += 1
    }
    num total = 0
    for there in best { total = fold(total, there) }
    return total
}
