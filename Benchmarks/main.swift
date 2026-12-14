import Foundation

let samples = [
    ("Short", "Он сказал... - \"Привет\"", 1),
    (
        "Prose",
        "Когда мы пришли в гости, за окном уже было темно. На столе лежали книги и стояла чашка чая. Мы с ним говорили о том, как провели лето.\n",
        70
    ),
    (
        "Mixed",
        "Он сказал... - \"Приходите 5-7 мая в 19:00, за 100 руб. с человека!\" Сайт https://example.com/a-b, почта mail@example.com\n",
        80
    ),
    ("Spaces", "До" + String(repeating: " ", count: 2000) + "после", 1),
    ("Large", "Мы с ним говорили о том, как провели лето. ", 2000),
]

let typograf = Typograf()
for (name, sample, count) in samples {
    let input = String(repeating: sample, count: count)
    let start = DispatchTime.now().uptimeNanoseconds
    let expected = typograf.process(input)
    let elapsed = DispatchTime.now().uptimeNanoseconds - start
    let repetitions = max(1, min(500, 100_000_000 / Int(max(1, elapsed))))
    var times: [Double] = []
    for _ in 0 ..< 5 {
        let begin = DispatchTime.now().uptimeNanoseconds
        for _ in 0 ..< repetitions {
            precondition(typograf.process(input).utf8.elementsEqual(expected.utf8))
        }
        let duration = DispatchTime.now().uptimeNanoseconds - begin
        times.append(Double(duration) / Double(repetitions) / 1e6)
    }
    let median = String(format: "%.3f", times.sorted()[2])
    print("\(name) (\(input.count) characters)  \(median) ms")
}
