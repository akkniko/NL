//  Индивидуальная работа: 20 программ на 20 языках программирования.
//  Раздел 5.4 — Swift. Преобразование TSV с координатами в GeoJSON.
//
//  Первая строка input.tsv содержит заголовки, среди которых обязательны
//  longitude и latitude. Каждая следующая строка превращается в GeoJSON
//  Feature с геометрией Point; остальные столбцы попадают в properties.
//  Координаты проверяются по диапазонам. Результат — output.geojson
//  (FeatureCollection).
//
//  Сборка и запуск:
//    swiftc main.swift -o geojson.exe
//    geojson.exe

import Foundation

func fail(_ message: String) -> Never {
    let data = Data((message + "\n").utf8)
    FileHandle.standardError.write(data)
    exit(1)
}

let inputPath = "input.tsv"
let outputPath = "output.geojson"

guard let content = try? String(contentsOfFile: inputPath, encoding: .utf8) else {
    fail("ERROR: cannot read \(inputPath)")
}

let lines = content.components(separatedBy: .newlines).filter { !$0.isEmpty }
guard let headerLine = lines.first else {
    fail("ERROR: empty input file")
}

let header = headerLine.components(separatedBy: "\t")
guard let longitudeIndex = header.firstIndex(of: "longitude"),
      let latitudeIndex = header.firstIndex(of: "latitude") else {
    fail("ERROR: longitude/latitude columns not found")
}

var features: [[String: Any]] = []

for (offset, line) in lines.dropFirst().enumerated() {
    let lineNumber = offset + 2
    let fields = line.components(separatedBy: "\t")

    guard fields.count == header.count else {
        fail("ERROR: line \(lineNumber): expected \(header.count) columns, got \(fields.count)")
    }

    guard let longitude = Double(fields[longitudeIndex]),
          let latitude = Double(fields[latitudeIndex]) else {
        fail("ERROR: line \(lineNumber): invalid coordinates")
    }

    guard longitude >= -180.0, longitude <= 180.0,
          latitude >= -90.0, latitude <= 90.0 else {
        fail("ERROR: line \(lineNumber): coordinates out of range")
    }

    var properties: [String: String] = [:]
    for (index, name) in header.enumerated()
        where index != longitudeIndex && index != latitudeIndex {
        properties[name] = fields[index]
    }

    let geometry: [String: Any] = [
        "type": "Point",
        "coordinates": [longitude, latitude]
    ]

    features.append([
        "type": "Feature",
        "geometry": geometry,
        "properties": properties
    ])
}

let collection: [String: Any] = [
    "type": "FeatureCollection",
    "features": features
]

do {
    let data = try JSONSerialization.data(
        withJSONObject: collection,
        options: [.prettyPrinted, .sortedKeys]
    )
    try data.write(to: URL(fileURLWithPath: outputPath))
} catch {
    fail("ERROR: cannot write \(outputPath): \(error.localizedDescription)")
}

print("Wrote \(features.count) feature(s) to \(outputPath)")
