// Plays GarageBand's sampled instruments without opening GarageBand.
// Usage: players job.json   (written by studio.mjs)
import AVFoundation

struct Part: Decodable { let instrument: String; let out: String; let notes: [[Double]] } // start, key, velocity, length
struct Job: Decodable { let rate: Double; let secs: Double; let parts: [Part] }

func play(_ part: Part, _ job: Job) throws {
  let format = AVAudioFormat(standardFormatWithSampleRate: job.rate, channels: 2)!
  let engine = AVAudioEngine(), sampler = AVAudioUnitSampler()
  engine.attach(sampler)
  engine.connect(sampler, to: engine.mainMixerNode, format: format)
  try engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 4096)
  try engine.start()
  try sampler.loadInstrument(at: URL(fileURLWithPath: part.instrument))

  // Let go of a key just before the same key is struck again.
  var events: [(frame: Int, on: Bool, key: UInt8, velocity: UInt8)] = []
  for note in part.notes {
    let start = Int(note[0] * job.rate), key = UInt8(note[1])
    var end = start + Int(note[3] * job.rate)
    for other in part.notes where other[1] == note[1] && other[0] > note[0] { end = min(end, Int(other[0] * job.rate) - 64) }
    events.append((start, true, key, UInt8(max(1, min(127, note[2])))))
    events.append((max(end, start + 1), false, key, 0))
  }
  events.sort { $0.frame != $1.frame ? $0.frame < $1.frame : !$0.on && $1.on }

  let total = Int(job.secs * job.rate)
  var pcm = [Float](repeating: 0, count: total * 2)
  let block = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4096)!
  var now = 0, next = 0
  while now < total {
    while next < events.count, events[next].frame <= now {
      let e = events[next]
      if e.on { sampler.startNote(e.key, withVelocity: e.velocity, onChannel: 0) } else { sampler.stopNote(e.key, onChannel: 0) }
      next += 1
    }
    let until = min(total, next < events.count ? events[next].frame : total)
    let count = min(4096, max(1, until - now))
    _ = try engine.renderOffline(AVAudioFrameCount(count), to: block)
    for i in 0..<count { for c in 0..<2 { pcm[(now + i) * 2 + c] = block.floatChannelData![c][i] } }
    now += count
  }
  try pcm.withUnsafeBufferPointer { Data(buffer: $0) }.write(to: URL(fileURLWithPath: part.out))
}

let job = try JSONDecoder().decode(Job.self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
for part in job.parts { try play(part, job) }
