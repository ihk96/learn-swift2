import Foundation

let fileURL = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("todo.json")
let store = TodoStore(fileURL: fileURL)

do {
    let command = try Command(arguments: Array(CommandLine.arguments.dropFirst()))
    var list = try store.load()

    switch command {
    case .list:
        for item in list.items {
            print("\(item.isDone ? "[x]" : "[ ]") \(item.id). \(item.title)")
        }
    case .add(let title):
        try list.add(title: title)
        try store.save(list)
    case .done(let id):
        try list.complete(id: id)
        try store.save(list)
    case .remove(let id):
        try list.remove(id: id)
        try store.save(list)
    }
} catch {
    print("오류: \(error)")
}